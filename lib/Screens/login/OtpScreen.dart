import 'package:flutter/material.dart';
import 'package:ob_park/widgets/pressable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';
import 'LoginSuccessTransitionScreen.dart';
import '../../services/store_location_mismatch_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class OtpScreen extends ConsumerStatefulWidget {
  final String phoneNumber;
  final String? verificationId;
  final int? resendToken;
  final bool isWhatsApp;

  const OtpScreen({
    super.key,
    required this.phoneNumber,
    this.verificationId,
    this.resendToken,
    this.isWhatsApp = false,
  });

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final List<TextEditingController> _controllers = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());
  bool _isVerifying = false;
  bool _isResending = false;
  bool _isSwitchingToSms = false;
  Timer? _resendTimer;
  int _resendCountdown = 0;
  String? _verificationId;
  int? _resendToken;
  late bool _isWhatsApp;

  @override
  void initState() {
    super.initState();
    _verificationId = widget.verificationId;
    _resendToken = widget.resendToken;
    _isWhatsApp = widget.isWhatsApp;
  }

  String get _maskedPhone {
    final digits = widget.phoneNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 4) {
      return '+91 ••••• ••${digits.substring(digits.length - 4)}';
    }
    return '+91 ${widget.phoneNumber}';
  }

  void _startResendTimer() {
    if (!mounted) return;
    setState(() {
      _resendCountdown = 120; // 2 minutes
    });
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
      } else if (_resendCountdown > 0) {
        setState(() {
          _resendCountdown--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  void _navigateHome() {
    StoreLocationMismatchService.resetSession();
    Navigator.pushAndRemoveUntil(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const LoginSuccessTransitionScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 260),
      ),
      (route) => false,
    );
  }

  Future<void> _verifyOtp() async {
    final code = _controllers.map((c) => c.text).join('');
    if (code.length < 6) return;

    if (_isWhatsApp) {
      if (_isVerifying) return;
      setState(() => _isVerifying = true);
      try {
        final success = await ref
            .read(authProvider.notifier)
            .verifyWhatsAppOtp(widget.phoneNumber, code);
        if (success && mounted) {
          _navigateHome();
        }
      } catch (e) {
        if (mounted) {
          final message = e.toString().contains('TimeoutException')
              ? 'Server took too long to respond. Please try again in a moment.'
              : e.toString().replaceFirst('Exception: ', '');
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }
      } finally {
        if (mounted) setState(() => _isVerifying = false);
      }
      return;
    }

    final verificationId = _verificationId;
    if (verificationId == null || verificationId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please request an SMS code first.')),
      );
      return;
    }

    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: code,
    );
    await _completeWithCredential(credential);
  }

  Future<void> _completeWithCredential(PhoneAuthCredential credential) async {
    if (_isVerifying) return;

    setState(() {
      _isVerifying = true;
    });

    try {
      final userCredential = await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await userCredential.user?.getIdToken();

      if (idToken != null && idToken.isNotEmpty) {
        final success = await ref.read(authProvider.notifier).loginWithFirebaseToken(idToken);

        if (success && mounted) {
          _navigateHome();
        }
      }
    } catch (e) {
      if (mounted) {
        final message = e.toString().contains('TimeoutException')
            ? 'Server took too long to respond. Please try again in a moment.'
            : 'Verification failed: $e';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isVerifying = false;
        });
      }
    }
  }

  Future<void> _switchToSmsFallback() async {
    if (_isSwitchingToSms || _isResending || _isVerifying) return;
    setState(() => _isSwitchingToSms = true);
    try {
      if (Platform.isIOS) {
        await Future<void>.delayed(const Duration(milliseconds: 1500));
      }
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91${widget.phoneNumber}',
        verificationCompleted: _completeWithCredential,
        verificationFailed: (error) {
          if (mounted) {
            setState(() => _isSwitchingToSms = false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.message ?? 'Unable to send SMS OTP')),
            );
          }
        },
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _isWhatsApp = false;
            _verificationId = verificationId;
            _resendToken = resendToken;
            _isSwitchingToSms = false;
            for (final controller in _controllers) {
              controller.clear();
            }
          });
          _focusNodes.first.requestFocus();
          _startResendTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('SMS verification code sent.')),
          );
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (_) {
      if (mounted) {
        setState(() => _isSwitchingToSms = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to send SMS OTP. Please try again.')),
        );
      }
    }
  }

  Future<void> _resendCode() async {
    if (_resendCountdown > 0 || _isResending) return;

    setState(() => _isResending = true);
    if (_isWhatsApp) {
      try {
        await ref.read(authProvider.notifier).sendWhatsAppOtp(widget.phoneNumber);
        if (!mounted) return;
        setState(() {
          for (final controller in _controllers) {
            controller.clear();
          }
        });
        _focusNodes.first.requestFocus();
        _startResendTimer();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new WhatsApp OTP has been sent.')),
        );
      } catch (e) {
        if (mounted) {
          final msg = e.toString().replaceFirst('Exception: ', '');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg.isNotEmpty ? msg : 'Unable to resend WhatsApp OTP.')),
          );
        }
      } finally {
        if (mounted) setState(() => _isResending = false);
      }
      return;
    }

    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: '+91${widget.phoneNumber}',
        forceResendingToken: _resendToken,
        verificationCompleted: _completeWithCredential,
        verificationFailed: (error) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.message ?? 'Unable to resend OTP')),
            );
          }
        },
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;
          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _isResending = false;
            for (final controller in _controllers) {
              controller.clear();
            }
          });
          _focusNodes.first.requestFocus();
          _startResendTimer();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('A new OTP has been sent.')),
          );
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Unable to resend OTP. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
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
              const Text(
                "Set up your Obpark account",
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Enter OTP title
              const Text(
                "Enter OTP",
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 20,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 10),

              Text(
                _isWhatsApp
                    ? "Enter the 6-digit code sent on WhatsApp to\n$_maskedPhone"
                    : "Enter the 6-digit code sent via SMS to\n$_maskedPhone",
                style: const TextStyle(
                  fontFamily: 'MicrogrammaRegular',
                  fontSize: 12,
                  color: Color(0xFF00392F),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              // OTP Fields
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (index) {
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: 44,
                    height: 52,
                    decoration: AppColors.frostedDecoration(borderRadius: 16),
                    child: Center(
                      child: TextField(
                        autofocus: index == 0,
                        controller: _controllers[index],
                        focusNode: _focusNodes[index],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                          fontFamily: 'HelveticaNeue',
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textPrimary,
                        ),
                        decoration: const InputDecoration(
                          counterText: '',
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          disabledBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        onChanged: (value) {
                          if (value.isNotEmpty) {
                            if (index < 5) {
                              FocusScope.of(context).requestFocus(_focusNodes[index + 1]);
                            } else {
                              _focusNodes[index].unfocus();
                              if (_controllers.every((c) => c.text.isNotEmpty)) {
                                _verifyOtp();
                              }
                            }
                          } else {
                            if (index > 0) {
                              FocusScope.of(context).requestFocus(_focusNodes[index - 1]);
                            }
                          }
                        },
                      ),
                    ),
                  );
                }),
              ),

              const SizedBox(height: 40),

              // Don't get OTP? Resend
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _resendCountdown == 0 && !_isResending ? _resendCode : null,
                child: Text.rich(
                  TextSpan(
                    text: "Don't get OTP? ",
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textPrimary,
                    ),
                    children: [
                      TextSpan(
                        text: _resendCountdown > 0
                            ? "Resend in 0${_resendCountdown ~/ 60}:${(_resendCountdown % 60).toString().padLeft(2, '0')}"
                            : _isResending
                                ? 'Sending...'
                            : "Resend",
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 16),

              // Verify Button
              Pressable(
                enabled: !_isVerifying,
                onTap: _isVerifying
                    ? null
                    : () {
                        if (_controllers.every((c) => c.text.isNotEmpty)) {
                          _verifyOtp();
                        }
                      },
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
                    child: _isVerifying
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.brandContrast,
                            ),
                          )
                        : const Text(
                            'Verify',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.brandContrast,
                              letterSpacing: 0.25,
                            ),
                          ),
                  ),
                ),
              ),

              if (_isWhatsApp) ...[
                const SizedBox(height: 18),
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _isSwitchingToSms ? null : _switchToSmsFallback,
                  child: Text(
                    _isSwitchingToSms ? 'Sending SMS...' : 'Send code by SMS instead',
                    style: const TextStyle(
                      fontFamily: 'MicrogrammaRegular',
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF00392F),
                      decoration: TextDecoration.underline,
                    ),
                    textAlign: TextAlign.center,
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
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _resendTimer?.cancel();
    super.dispose();
  }
}
