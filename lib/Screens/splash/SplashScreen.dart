import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../onboarding/Onboarding1.dart';
import '../homescreen/HomeScreen.dart';
import '../../data/services/api_client.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnim;
  late Animation<double> _scaleAnim;
  late Animation<double> _textFadeAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeAnim = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _scaleAnim = Tween<double>(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
    // Branding text fades in smoothly after the logo settles
    _textFadeAnim = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1.0, curve: Curves.easeIn),
    );
    _controller.forward();
    _navigateToNext();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToNext() async {
    await Future.delayed(const Duration(milliseconds: 1800));
    final accessToken = await ApiClient().getAccessToken();
    final isLoggedIn = accessToken?.isNotEmpty == true;

    if (!mounted) return;

    if (isLoggedIn) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const ObparkHomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final double shortestSide = constraints.biggest.shortestSide;
          final bool isTablet = shortestSide >= 600;
          final double logoWidth = (shortestSide * 0.34).clamp(110.0, 220.0);
          final double wordmarkWidth = (shortestSide * 0.40).clamp(130.0, 260.0);
          final double bottomOffset =
              (constraints.maxHeight * 0.055).clamp(28.0, 64.0);

          return Stack(
            fit: StackFit.expand,
            children: [
              // 1. Responsive Background Image
              Image.asset(
                'assets/images/splash_screen_new.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                cacheWidth: isTablet ? 1600 : 1080,
              ),

              // 2. Center Logo & Brand Name
              Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: constraints.maxHeight * 0.06),
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: ScaleTransition(
                      scale: _scaleAnim,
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

              // 3. Bottom Slogan & Subtitle
              Positioned(
                left: 20,
                right: 20,
                bottom: bottomOffset,
                child: SafeArea(
                  top: false,
                  child: FadeTransition(
                    opacity: _textFadeAnim,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'FIND. PARK. NAVIGATE',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.brandContrast,
                            fontSize: isTablet ? 22 : 17,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.6,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Powered by AI/AR',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            color: AppColors.brandContrast.withValues(alpha: 0.85),
                            fontSize: isTablet ? 15 : 12.5,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
