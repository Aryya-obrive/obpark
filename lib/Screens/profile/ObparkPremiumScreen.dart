import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ob_park/core/theme/app_colors.dart';
import 'package:ob_park/widgets/CustomBackButton.dart';
import 'package:ob_park/widgets/pressable.dart';

class ObparkPremiumScreen extends ConsumerStatefulWidget {
  const ObparkPremiumScreen({super.key});

  @override
  ConsumerState<ObparkPremiumScreen> createState() =>
      _ObparkPremiumScreenState();
}

class _ObparkPremiumScreenState extends ConsumerState<ObparkPremiumScreen> {
  static const Color primaryDark = AppColors.textPrimary;

  final List<GlobalKey> _cardKeys = List.generate(4, (_) => GlobalKey());

  static const List<
      ({
        IconData icon,
        String title,
        String description,
        List<String> features,
      })> _services = [
    (
      icon: Icons.apartment,
      title: 'Residential Societies',
      description: 'RFID / Camera based entry/exit for visitors and residents',
      features: [
        'Automated boom barrier integration',
        'ANPR High-Speed Number Plate Recognition',
        'Visitor pre-approval via mobile app',
        '24/7 dedicated society support',
      ],
    ),
    (
      icon: Icons.storefront,
      title: 'Malls & Retail Centers',
      description: 'FASTag powered cashless payment with ZERO human touch',
      features: [
        '100% FASTag automated tolling & checkout',
        'Dynamic digital slot guidance display',
        'Zero queues during peak mall hours',
        'Real-time revenue & audit dashboard',
      ],
    ),
    (
      icon: Icons.business,
      title: 'Corporate Office',
      description: 'Smart parking solutions and digital valet services',
      features: [
        'Reserved employee parking allocation',
        'VIP & Client guest slot reservations',
        'On-demand professional valet drivers',
        'Multi-tenant office management',
      ],
    ),
    (
      icon: Icons.event,
      title: 'Events & Concerts',
      description: 'On-demand parking lots near your venue with valet drivers',
      features: [
        'Large-scale crowd traffic marshalling',
        'Nearby overflow parking lot tie-ups',
        'Live parking capacity monitoring',
        'End-to-end event valet management',
      ],
    ),
  ];

  void _expandServiceCard(
    BuildContext context, {
    required GlobalKey cardKey,
    required IconData icon,
    required String title,
    required String description,
    required List<String> features,
  }) {
    final screenSize = MediaQuery.of(context).size;
    Rect sourceRect = Rect.fromCenter(
      center: Offset(screenSize.width / 2, screenSize.height / 2),
      width: (screenSize.width - 44) / 2,
      height: 220,
    );

    final renderObj = cardKey.currentContext?.findRenderObject();
    if (renderObj is RenderBox && renderObj.hasSize) {
      final topLeft = renderObj.localToGlobal(Offset.zero);
      sourceRect = topLeft & renderObj.size;
    }

    Navigator.of(context).push<void>(
      PageRouteBuilder<void>(
        opaque: false,
        barrierDismissible: true,
        barrierColor: const Color(0xFF263431).withValues(alpha: 0.18),
        transitionDuration: const Duration(milliseconds: 340),
        reverseTransitionDuration: const Duration(milliseconds: 250),
        pageBuilder: (routeCtx, animation, _) {
          final mq = MediaQuery.of(routeCtx);
          final double targetWidth =
              (mq.size.width - 32).clamp(280.0, 440.0);
          final double maxTargetHeight =
              (mq.size.height - mq.padding.top - mq.padding.bottom - 48)
                  .clamp(280.0, 440.0);
          final double targetLeft = (mq.size.width - targetWidth) / 2;
          final double targetTop =
              ((mq.size.height - maxTargetHeight) / 2).clamp(
            mq.padding.top + 16,
            mq.size.height - maxTargetHeight - mq.padding.bottom - 16,
          );
          final Rect targetRect = Rect.fromLTWH(
            targetLeft,
            targetTop,
            targetWidth,
            maxTargetHeight,
          );

          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          );

          return AnimatedBuilder(
            animation: curved,
            builder: (context, child) {
              final double t = curved.value;
              final Rect rect = Rect.lerp(sourceRect, targetRect, t)!;
              final double radius = lerpDouble(20.0, 16.0, t)!;
              final double contentOpacity =
                  ((t - 0.16) / 0.84).clamp(0.0, 1.0);

              return Stack(
                children: [
                  Positioned.fromRect(
                    rect: rect,
                    child: RepaintBoundary(
                      child: Material(
                        type: MaterialType.transparency,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(radius),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                            child: Container(
                              decoration: AppColors.liquidGlassDecoration(
                                borderRadius: radius,
                              ),
                              child: Opacity(
                                opacity: contentOpacity,
                                child: child,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: primaryDark, size: 26),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.pop(routeCtx),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.65),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    description,
                    style: const TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'KEY CAPABILITIES',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...features.map(
                    (f) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.check_circle,
                            size: 16,
                            color: AppColors.success,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              f,
                              style: const TextStyle(
                                fontFamily: 'HelveticaNeue',
                                fontSize: 13,
                                color: AppColors.textPrimary,
                                height: 1.35,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Pressable(
                    onTap: () {
                      Navigator.pop(routeCtx);
                      _showCallbackSuccessDialog(context, serviceName: title);
                    },
                    child: Container(
                      width: double.infinity,
                      height: 48,
                      decoration: AppColors.skeuomorphicCtaDecoration(
                        borderRadius: 10,
                      ),
                      child: const Center(
                        child: Text(
                          'Request Solution Quote',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandContrast,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _showCallbackSuccessDialog(BuildContext context, {String? serviceName}) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration:
                    AppColors.liquidGlassDecoration(borderRadius: 18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: const BoxDecoration(
                        color: AppColors.secondarySurface,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.phone_in_talk,
                        color: primaryDark,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Request Received!',
                      style: TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: primaryDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      serviceName != null
                          ? 'Thank you for your interest in $serviceName. Our enterprise expert will call you back within 15 minutes.'
                          : 'Thank you for your request. Our enterprise consultant will call you back shortly with custom pricing and details.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'HelveticaNeue',
                        fontSize: 12.5,
                        color: AppColors.textPrimary,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Pressable(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: double.infinity,
                        height: 46,
                        decoration: AppColors.skeuomorphicCtaDecoration(
                          borderRadius: 10,
                        ),
                        child: const Center(
                          child: Text(
                            'Got It',
                            style: TextStyle(
                              fontFamily: 'HelveticaNeue',
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: AppColors.brandContrast,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Container(
            height: 380,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.secondarySurface,
                  AppColors.background,
                  AppColors.background,
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildAppBar(),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const SizedBox(height: 8),
                        const Text(
                          'The best of obpark\nservices for your needs',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Over 7,500 societies, 500+ corporates and\n100+ malls use various Obpark services.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 11,
                            color: Color(0xFF455A64),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Our Services',
                          style: TextStyle(
                            fontFamily: 'HelveticaNeue',
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: primaryDark,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // 2x2 Grid of Services
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildServiceCard(context, 0)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildServiceCard(context, 1)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: _buildServiceCard(context, 2)),
                            const SizedBox(width: 12),
                            Expanded(child: _buildServiceCard(context, 3)),
                          ],
                        ),

                        const SizedBox(height: 28),
                        _buildRequestButton(context),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar() {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          CustomBackButton(),
        ],
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, int index) {
    final svc = _services[index];
    final cardKey = _cardKeys[index];

    void openExpanded() => _expandServiceCard(
          context,
          cardKey: cardKey,
          icon: svc.icon,
          title: svc.title,
          description: svc.description,
          features: svc.features,
        );

    return Pressable(
      onTap: openExpanded,
      child: Container(
        key: cardKey,
        constraints: const BoxConstraints(minHeight: 220),
        padding: const EdgeInsets.all(14),
        decoration: AppColors.claymorphicDecoration(borderRadius: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(svc.icon, size: 24, color: primaryDark),
                ),
                const SizedBox(height: 10),
                Text(
                  svc.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: primaryDark,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  svc.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'HelveticaNeue',
                    fontSize: 10,
                    color: AppColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Pressable(
              onTap: openExpanded,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: AppColors.frostedDecoration(borderRadius: 10),
                child: const Center(
                  child: Text(
                    'Know More',
                    style: TextStyle(
                      fontFamily: 'HelveticaNeue',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: primaryDark,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequestButton(BuildContext context) {
    return Pressable(
      onTap: () => _showCallbackSuccessDialog(context),
      child: Container(
        width: double.infinity,
        height: 54,
        decoration: AppColors.skeuomorphicCtaDecoration(borderRadius: 10),
        alignment: Alignment.center,
        child: const Text(
          'Request a Call Back',
          style: TextStyle(
            fontFamily: 'HelveticaNeue',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: AppColors.brandContrast,
          ),
        ),
      ),
    );
  }
}
