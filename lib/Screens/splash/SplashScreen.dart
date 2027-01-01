import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/services/app_update_service.dart';
import '../../data/services/api_client.dart';
import '../homescreen/HomeScreen.dart';
import '../onboarding/Onboarding1.dart';
import 'ForceUpdateScreen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _bgFadeAnim;
  late final Animation<double> _logoFadeAnim;
  late final Animation<double> _logoScaleAnim;
  late final Animation<Offset> _logoSlideAnim;
  late final Animation<double> _taglineFadeAnim;
  late final Animation<Offset> _taglineSlideAnim;

  bool? _isLoggedIn;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );

    // 1. Background artwork fade-in (0.0 -> 0.55)
    _bgFadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
    );

    // 2. Center logo + wordmark (0.12 -> 0.78)
    _logoFadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.12, 0.72, curve: Curves.easeOut),
    );
    _logoScaleAnim = Tween<double>(begin: 0.84, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.78, curve: Curves.easeOutCubic),
      ),
    );
    _logoSlideAnim = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.12, 0.78, curve: Curves.easeOutCubic),
      ),
    );

    // 3. Bottom tagline (0.35 -> 1.0)
    _taglineFadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.95, curve: Curves.easeOut),
    );
    _taglineSlideAnim = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();
    _resolveAndNavigate();
  }

  Future<void> _resolveAndNavigate() async {
    final results = await Future.wait([
      _checkSession(),
      AppUpdateService.instance.checkForRequiredUpdate(),
      Future<void>.delayed(const Duration(milliseconds: 1850)),
    ]);
    final loggedIn = results[0] as bool;
    final updateInfo = results[1] as AppUpdateInfo?;
    if (!mounted || _hasNavigated) return;
    _pushNextScreen(loggedIn, updateInfo: updateInfo);
  }

  Future<bool> _checkSession() async {
    try {
      final accessToken = await ApiClient().getAccessToken();
      final loggedIn = accessToken?.isNotEmpty == true;
      _isLoggedIn = loggedIn;
      return loggedIn;
    } catch (_) {
      _isLoggedIn = false;
      return false;
    }
  }

  Future<void> _handleTapToSkip() async {
    if (_hasNavigated) return;
    final results = await Future.wait([
      _isLoggedIn != null ? Future.value(_isLoggedIn!) : _checkSession(),
      AppUpdateService.instance.checkForRequiredUpdate(),
    ]);
    final loggedIn = results[0] as bool;
    final updateInfo = results[1] as AppUpdateInfo?;
    if (!mounted || _hasNavigated) return;
    _pushNextScreen(loggedIn, updateInfo: updateInfo);
  }

  void _pushNextScreen(bool isLoggedIn, {AppUpdateInfo? updateInfo}) {
    if (_hasNavigated || !mounted) return;
    _hasNavigated = true;

    final Widget target = updateInfo != null
        ? ForceUpdateScreen(info: updateInfo)
        : (isLoggedIn ? const ObparkHomeScreen() : const OnboardingScreen());

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 650),
        pageBuilder: (context, animation, secondaryAnimation) => target,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeInOutCubic,
          );
          return FadeTransition(
            opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _handleTapToSkip,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final double height = constraints.maxHeight;
            final double shortestSide = constraints.biggest.shortestSide;
            final bool isTabletOrWide =
                height > 0 && (width / height) > 0.56;
            final bool isTablet = shortestSide >= 600;
            final double logoWidth =
                (shortestSide * 0.34).clamp(110.0, 220.0);
            final double wordmarkWidth =
                (shortestSide * 0.40).clamp(130.0, 260.0);
            final double bottomOffset = (height * 0.055).clamp(28.0, 64.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Background Artwork (adaptive phone vs tablet/wide)
                FadeTransition(
                  opacity: _bgFadeAnim,
                  child: isTabletOrWide
                      ? Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                AppColors.background,
                                Color(0xFFECF2E7),
                                AppColors.brandPrimary,
                              ],
                              stops: [0.0, 0.58, 1.0],
                            ),
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 520),
                              child: Image.asset(
                                'assets/images/splash_screen_new.png',
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                                cacheWidth: 1400,
                              ),
                            ),
                          ),
                        )
                      : Image.asset(
                          'assets/images/splash_screen_new.png',
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                          cacheWidth: 1080,
                        ),
                ),

                // 2. Center Logo & OBPARK Wordmark (#2A2720 contrast)
                Center(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: height * 0.06),
                    child: FadeTransition(
                      opacity: _logoFadeAnim,
                      child: SlideTransition(
                        position: _logoSlideAnim,
                        child: ScaleTransition(
                          scale: _logoScaleAnim,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SvgPicture.asset(
                                'assets/images/app icon and logo/OBPARK FINAL LOGO (1).svg',
                                width: logoWidth,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(height: isTablet ? 20 : 14),
                              SvgPicture.asset(
                                'assets/images/splash_screenlogo/name_under_logo.svg',
                                width: wordmarkWidth,
                                fit: BoxFit.contain,
                                colorFilter: const ColorFilter.mode(
                                  AppColors.brandContrast,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Bottom Tagline
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: bottomOffset,
                  child: SafeArea(
                    top: false,
                    child: FadeTransition(
                      opacity: _taglineFadeAnim,
                      child: SlideTransition(
                        position: _taglineSlideAnim,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'FIND. PARK. NAVIGATE',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: AppColors.brandContrast,
                                fontSize: isTablet ? 22 : 17,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Powered by AI/AR',
                              style: TextStyle(
                                fontFamily: 'HelveticaNeue',
                                color: AppColors.brandContrast
                                    .withValues(alpha: 0.85),
                                fontSize: isTablet ? 15 : 13,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 1.0,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
