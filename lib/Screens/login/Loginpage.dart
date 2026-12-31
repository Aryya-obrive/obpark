import 'package:flutter/material.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'OtpScreen.dart';
import '../../providers/user_provider.dart';
import '../../providers/auth_provider.dart';
import 'LoginSuccessTransitionScreen.dart';
import '../../services/store_location_mismatch_service.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class ObparkLoginScreen extends ConsumerStatefulWidget {
  const ObparkLoginScreen({super.key});

  @override
  ConsumerState<ObparkLoginScreen> createState() => _ObparkLoginScreenState();
}

class _ObparkLoginScreenState extends ConsumerState<ObparkLoginScreen> {
  final TextEditingController phoneController = TextEditingController();
  bool _isRequestingOtp = false;
  bool _loadingDialogVisible = false;
  bool _hasNavigated = false;

  Future<void> _requestOtp() async {
    final phone = phoneController.text.trim();
    if (phone.isEmpty || phone.length < 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid phone number')),
      );
      return;
    }
    if (_isRequestingOtp) return;

    setState(() => _isRequestingOtp = true);
    _loadingDialogVisible = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    ).then((_) => _loadingDialogVisible = false);

    try {
      // On iOS, APNs token registration is asynchronous. Firebase Phone Auth
      // requires a valid APNs device token before calling verifyPhoneNumber.
      // A brief delay allows the OS to complete APNs registration and deliver
      // the token to Firebase via didRegisterForRemoteNotificationsWithDeviceToken.
      if (Platform.isIOS) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      }

      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91$phone', // Assumes India for now.
        verificationCompleted: _verificationCompleted,
        verificationFailed: (FirebaseAuthException error) {
          _closeLoadingDialog();
          _showMessage(error.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          if (_hasNavigated) return;
          _closeLoadingDialog();
          ref.read(userProvider.notifier).updatePhoneNumber(phone);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => OtpScreen(
                phoneNumber: phone,
                verificationId: verificationId,
                resendToken: resendToken,
              ),
            ),
          );
        },
        codeAutoRetrievalTimeout: (_) {},
      );
    } on PlatformException catch (e) {
      _closeLoadingDialog();
      _showMessage('Unable to send OTP. Please check your connection and try again. (${e.code})');
    } catch (error) {
      _closeLoadingDialog();
      _showMessage('Unable to send OTP. Please try again.');
    } finally {
      if (mounted) setState(() => _isRequestingOtp = false);
    }
  }

  Future<void> _verificationCompleted(PhoneAuthCredential credential) async {
    try {
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await userCredential.user?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Firebase did not return an ID token.');
      }

      final success = await ref.read(authProvider.notifier).loginWithFirebaseToken(idToken);
      if (!success || !mounted || _hasNavigated) return;

      _hasNavigated = true;
      _closeLoadingDialog();
      StoreLocationMismatchService.resetSession();
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const LoginSuccessTransitionScreen(),
        ),
        (route) => false,
      );
    } catch (error) {
      _closeLoadingDialog();
      _showMessage('Automatic verification failed. Enter the OTP manually.');
    }
  }

  void _closeLoadingDialog() {
    if (!_loadingDialogVisible || !mounted) return;
    _loadingDialogVisible = false;
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }
  bool _isGoogleLoading = false;
  bool _isAppleLoading = false;
  bool _googleInitialized = false;

  // Web OAuth 2.0 client ID (client_type: 3) from google-services.json.
  // Required by google_sign_in v7+ so that Google Play Services returns an
  // OpenID Connect ID token. Without this, idToken is always null.
  static const String _googleWebClientId =
      '264429038315-e9n28dm8ci4o2tm519r7c2l7hplg8ih0.apps.googleusercontent.com';
  static const String _googleIosClientId =
      '264429038315-oeqc3i5ef9t9h1l3to1vimuifulue8cl.apps.googleusercontent.com';

  Future<void> _signInWithGoogle() async {
    setState(() => _isGoogleLoading = true);
    try {
      if (!_googleInitialized) {
        await GoogleSignIn.instance.initialize(
          serverClientId: _googleWebClientId,
          clientId: Platform.isIOS ? _googleIosClientId : null,
        );
        _googleInitialized = true;
      }

      final GoogleSignInAccount account;
      try {
        account = await GoogleSignIn.instance.authenticate();
      } on GoogleSignInException catch (e) {
        // Credential Manager may report a signing/package/server-client
        // configuration problem as `canceled` after the account picker. Do
        // not silently return here, otherwise a production-only auth failure
        // looks like the button did nothing.
        final description = e.description;
        final details = e.details;
        debugPrint(
          'Google sign-in exception: code=${e.code}, '
          'description=$description, details=$details',
        );
        if (!mounted) return;
        final suffix = [
          if (description != null && description.isNotEmpty) description,
          if (details != null) details.toString(),
        ].join(' — ');
        _showMessage(
          suffix.isEmpty
              ? 'Google sign-in failed (${e.code.name}).'
              : 'Google sign-in failed (${e.code.name}): $suffix',
        );
        return;
      }

      final idToken = account.authentication.idToken;
      if (idToken == null) throw Exception('No Google ID token');

      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final firebaseToken = await userCredential.user?.getIdToken();
      if (firebaseToken == null) throw Exception('No Firebase ID token');

      final success = await ref
          .read(authProvider.notifier)
          .loginWithFirebaseToken(firebaseToken);
      if (success && mounted) {
        StoreLocationMismatchService.resetSession();
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const LoginSuccessTransitionScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 260),
          ),
          (route) => false,
        );
      }
    } catch (e) {
      if (mounted) {
        final message = e.toString().contains('TimeoutException')
            ? 'Server took too long to respond. Please try again in a moment.'
            : 'Google sign-in failed: $e';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
    } finally {
      if (mounted) setState(() => _isGoogleLoading = false);
    }
  }

  Future<void> _signInWithApple() async {
    if (!Platform.isIOS) return;
    setState(() => _isAppleLoading = true);
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final oauthCredential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      final userCredential =
          await FirebaseAuth.instance.signInWithCredential(oauthCredential);

      // Update display name from Apple on first sign-in
      final givenName = appleCredential.givenName;
      final familyName = appleCredential.familyName;
      if (givenName != null &&
          userCredential.user?.displayName == null) {
        await userCredential.user?.updateDisplayName('$givenName $familyName');
      }

      final firebaseToken = await userCredential.user?.getIdToken();
      if (firebaseToken == null) throw Exception('No Firebase ID token');

      final success = await ref
          .read(authProvider.notifier)
          .loginWithFirebaseToken(firebaseToken);
      if (success && mounted) {
        StoreLocationMismatchService.resetSession();
        Navigator.pushAndRemoveUntil(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                const LoginSuccessTransitionScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 260),
          ),
          (route) => false,
        );
      }
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) return; // user cancelled
      if (mounted) _showMessage('Apple sign-in failed: ${e.message}');
    } catch (e) {
      if (mounted) _showMessage('Apple sign-in failed: $e');
    } finally {
      if (mounted) setState(() => _isAppleLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),

              // OBPARK Logo
              Center(
                child: SvgPicture.asset(
                  'assets/images/app icon and logo/OBPARK FINAL LOGO (1).svg',
                  height: 52,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 16),

              // Set up your Obpark account text
              Text(
                "Set up your Obpark account",
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textPrimary.withValues(alpha: 0.78),
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 36),

              // Login with Phone title
              const Text(
                "Login with Phone",
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Mobile Number Label
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Mobile Number",
                  style: TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(height: 6),

              // Mobile Number TextField Container
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.frostedFieldFill,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.84),
                    width: 1.1,
                  ),
                ),
                child: TextField(
                  autofocus: false,
                  controller: phoneController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textPrimary,
                    letterSpacing: 0.6,
                  ),
                  decoration: const InputDecoration(
                    hintText: '9523456978',
                    hintStyle: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.6,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Login Button
              Pressable(
                enabled: !_isRequestingOtp,
                onTap: _isRequestingOtp ? null : _requestOtp,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: AppColors.primaryBannerGradient,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.70),
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.textPrimary.withValues(alpha: 0.08),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: _isRequestingOtp
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.brandContrast,
                            ),
                          )
                        : const Text(
                            'Get OTP',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                              letterSpacing: 0.25,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Divider with OR
              Row(
                children: [
                  const Expanded(
                    child: Divider(color: AppColors.frostedDivider),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 13,
                        color: AppColors.textPrimary.withValues(alpha: 0.65),
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Divider(color: AppColors.frostedDivider),
                  ),
                ],
              ),

              const SizedBox(height: 18),

              // Continue with Google
              Pressable(
                enabled: !_isGoogleLoading,
                onTap: _isGoogleLoading ? null : _signInWithGoogle,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: AppColors.frostedDecoration(borderRadius: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _isGoogleLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.brandContrast,
                              ),
                            )
                          : const Text(
                              'G',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF4285F4),
                              ),
                            ),
                      const SizedBox(width: 10),
                      const Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Sign in with Apple — shown on iOS only (Apple Guideline 4.8)
              if (Platform.isIOS) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 49,
                  child: OutlinedButton.icon(
                    onPressed: _isAppleLoading ? null : _signInWithApple,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.textSecondary, width: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      backgroundColor: Colors.black,
                    ),
                    icon: _isAppleLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.apple, color: Colors.white, size: 22),
                    label: const Text(
                      'Sign in with Apple',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],

              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    phoneController.dispose();
    super.dispose();
  }
}
