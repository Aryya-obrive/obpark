import 'package:flutter/material.dart';
import '../login/Loginpage.dart';
import 'package:ob_park/core/theme/app_colors.dart';

class OnboardingScreen extends StatefulWidget {
  final int initialPage;
  const OnboardingScreen({super.key, this.initialPage = 0});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  final List<OnboardingData> _pages = const [
    OnboardingData(
      image: 'assets/images/onboarding1.png',
      title: 'FIND',
      subtitle: 'Your Smarter way to park in\nany indoor space.',
    ),
    OnboardingData(
      image: 'assets/images/onboarding2.png',
      title: 'PARK',
      subtitle: 'Seamless parking,\nwhenever you go.',
    ),
    OnboardingData(
      image: 'assets/images/onboarding3.png',
      title: 'NAVIGATE',
      subtitle: 'From entrance to parking\nspot, effortlessly.',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageController = PageController(initialPage: widget.initialPage);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const ObparkLoginScreen()),
    );
  }

  void _skipToLast() {
    _pageController.animateToPage(
      2,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
      );
    } else {
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final imageHeight = (size.height * 0.40).clamp(240.0, 360.0);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.secondarySurface,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Page View for Illustrations and Content
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (index) {
                    setState(() => _currentPage = index);
                  },
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    final data = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(flex: 2),

                          // Illustration Image
                          Image.asset(
                            data.image,
                            height: imageHeight,
                            fit: BoxFit.contain,
                            cacheWidth: 960,
                          ),

                          const Spacer(flex: 1),

                          // Title
                          Text(
                            data.title,
                            style: const TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: AppColors.brandContrast,
                              letterSpacing: 2.0,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const SizedBox(height: 12),

                          // Subtitle
                          Text(
                            data.subtitle,
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 14.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary.withValues(alpha: 0.82),
                              height: 1.45,
                              letterSpacing: 0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),

                          const Spacer(flex: 2),
                        ],
                      ),
                    );
                  },
                ),
              ),

              // Bottom Controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                child: _currentPage == 2
                    ? _buildGetStartedButton()
                    : _buildBottomNavRow(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Row for Screen 1 & 2: SKIP (left) — Dots (center) — NEXT (right)
  Widget _buildBottomNavRow() {
    return SizedBox(
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // SKIP on Left
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: _skipToLast,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              child: Text(
                'SKIP',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.brandContrast.withValues(alpha: 0.72),
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),

          // 3 Indicator Dots in Center
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (index) {
              final isActive = index == _currentPage;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: isActive ? 22 : 7,
                height: 7,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  color: isActive
                      ? AppColors.brandContrast
                      : AppColors.border,
                ),
              );
            }),
          ),

          // NEXT on Right
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _nextPage,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              ),
              child: const Text(
                'NEXT',
                style: TextStyle(
                  fontFamily: 'HelveticaNeue',
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.brandContrast,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Button for Screen 3: "Get Started" Pill Button
  Widget _buildGetStartedButton() {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: AppColors.brandPrimary,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.brandPrimary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: _goToLogin,
          child: const Center(
            child: Text(
              'Get Started',
              style: TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.brandContrast,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingData {
  final String image;
  final String title;
  final String subtitle;

  const OnboardingData({
    required this.image,
    required this.title,
    required this.subtitle,
  });
}



