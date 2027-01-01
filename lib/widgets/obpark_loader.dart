import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Clean OBpark loading indicator (compact ring or shimmer card fallback).
class ObparkLoader extends StatelessWidget {
  final bool compact;
  final String? message;
  final double size;

  const ObparkLoader({
    super.key,
    this.compact = false,
    this.message,
    this.size = 96,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return const Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.4,
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.brandContrast),
            backgroundColor: AppColors.secondarySurface,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const ObparkShimmerCard(),
          const SizedBox(height: 12),
          const ObparkShimmerCard(),
          if (message != null && message!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              message!,
              style: const TextStyle(
                fontFamily: 'HelveticaNeue',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lightweight shimmer placeholder box for skeleton loading states.
class ObparkShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final double borderRadius;

  const ObparkShimmerBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = 12,
  });

  @override
  State<ObparkShimmerBox> createState() => _ObparkShimmerBoxState();
}

class _ObparkShimmerBoxState extends State<ObparkShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1250),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final slide = (_controller.value * 2.0) - 1.0;
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              gradient: LinearGradient(
                begin: Alignment(slide - 0.85, -0.2),
                end: Alignment(slide + 0.85, 0.2),
                colors: const [
                  Color(0xFFEAF2EF),
                  Color(0xFFF7FAF8),
                  Color(0xFFEAF2EF),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Reusable skeleton card for list/booking/service/vehicle loading states.
class ObparkShimmerCard extends StatelessWidget {
  final double height;

  const ObparkShimmerCard({super.key, this.height = 104});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE3EAE6)),
      ),
      child: const Row(
        children: [
          ObparkShimmerBox(width: 68, height: 68, borderRadius: 10),
          SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ObparkShimmerBox(height: 14, borderRadius: 6),
                SizedBox(height: 8),
                ObparkShimmerBox(width: 140, height: 11, borderRadius: 6),
                SizedBox(height: 10),
                ObparkShimmerBox(width: 90, height: 11, borderRadius: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Full dashboard skeleton matching HomeScreen structure on slow networks.
class ObparkHomeDashboardSkeleton extends StatelessWidget {
  const ObparkHomeDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row: greeting + avatar + notification bell
              const Row(
                children: [
                  ObparkShimmerBox(width: 42, height: 42, borderRadius: 21),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ObparkShimmerBox(width: 120, height: 14, borderRadius: 6),
                        SizedBox(height: 6),
                        ObparkShimmerBox(width: 170, height: 11, borderRadius: 6),
                      ],
                    ),
                  ),
                  ObparkShimmerBox(width: 38, height: 38, borderRadius: 10),
                ],
              ),
              const SizedBox(height: 16),

              // Search bar skeleton
              const ObparkShimmerBox(height: 48, borderRadius: 12),
              const SizedBox(height: 18),

              // Hero banner skeleton
              const ObparkShimmerBox(height: 148, borderRadius: 14),
              const SizedBox(height: 20),

              // Quick services 2x2 grid skeleton
              const ObparkShimmerBox(width: 130, height: 14, borderRadius: 6),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(child: ObparkShimmerBox(height: 92, borderRadius: 12)),
                  SizedBox(width: 12),
                  Expanded(child: ObparkShimmerBox(height: 92, borderRadius: 12)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: const [
                  Expanded(child: ObparkShimmerBox(height: 92, borderRadius: 12)),
                  SizedBox(width: 12),
                  Expanded(child: ObparkShimmerBox(height: 92, borderRadius: 12)),
                ],
              ),
              const SizedBox(height: 20),

              // Nearby parking / ad card skeleton
              const ObparkShimmerBox(width: 150, height: 14, borderRadius: 6),
              const SizedBox(height: 12),
              const ObparkShimmerCard(height: 112),
              const SizedBox(height: 16),
              const ObparkShimmerBox(height: 110, borderRadius: 14),
            ],
          ),
        ),
      ),
    );
  }
}

/// Horizontal featured products row skeleton for StoreScreen.
class ObparkStoreFeaturedSkeleton extends StatelessWidget {
  const ObparkStoreFeaturedSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 10),
          child: Row(
            children: [
              ObparkShimmerBox(width: 96, height: 16, borderRadius: 6),
              SizedBox(width: 10),
              ObparkShimmerBox(width: 84, height: 22, borderRadius: 8),
            ],
          ),
        ),
        SizedBox(
          height: 224,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: 3,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (_, __) => Container(
              width: 154,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE3EAE6)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ObparkShimmerBox(height: 110, borderRadius: 10),
                  SizedBox(height: 10),
                  ObparkShimmerBox(width: 72, height: 10, borderRadius: 5),
                  SizedBox(height: 6),
                  ObparkShimmerBox(height: 13, borderRadius: 5),
                  SizedBox(height: 6),
                  ObparkShimmerBox(width: 90, height: 13, borderRadius: 5),
                  Spacer(),
                  ObparkShimmerBox(width: 58, height: 15, borderRadius: 6),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 2-column product card skeleton grid for StoreScreen.
class ObparkStoreProductGridSkeleton extends StatelessWidget {
  final int itemCount;
  final double bottomClearance;

  const ObparkStoreProductGridSkeleton({
    super.key,
    this.itemCount = 6,
    this.bottomClearance = 100,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomClearance),
      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (_, __) => Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE3EAE6)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ObparkShimmerBox(height: 118, borderRadius: 10),
                SizedBox(height: 10),
                ObparkShimmerBox(width: 76, height: 10, borderRadius: 5),
                SizedBox(height: 6),
                ObparkShimmerBox(height: 13, borderRadius: 5),
                SizedBox(height: 6),
                ObparkShimmerBox(width: 105, height: 12, borderRadius: 5),
                Spacer(),
                ObparkShimmerBox(width: 62, height: 15, borderRadius: 6),
              ],
            ),
          ),
          childCount: itemCount,
        ),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.72,
        ),
      ),
    );
  }
}

/// Skeleton layout for My Cart while loading items from backend.
class ObparkCartSkeleton extends StatelessWidget {
  const ObparkCartSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ObparkShimmerCard(height: 92),
        SizedBox(height: 14),
        ObparkShimmerCard(height: 92),
        SizedBox(height: 18),
        ObparkShimmerBox(height: 54, borderRadius: 12),
        SizedBox(height: 18),
        ObparkShimmerBox(height: 150, borderRadius: 14),
      ],
    );
  }
}

/// Skeleton layout for Apply Coupon screen.
class ObparkCouponListSkeleton extends StatelessWidget {
  final int count;

  const ObparkCouponListSkeleton({super.key, this.count = 3});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int i = 0; i < count; i++)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE3EAE6)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ObparkShimmerBox(width: 90, height: 26, borderRadius: 8),
                    Spacer(),
                    ObparkShimmerBox(width: 68, height: 28, borderRadius: 8),
                  ],
                ),
                SizedBox(height: 12),
                ObparkShimmerBox(width: 170, height: 14, borderRadius: 6),
                SizedBox(height: 8),
                ObparkShimmerBox(width: 220, height: 11, borderRadius: 6),
              ],
            ),
          ),
      ],
    );
  }
}

/// Skeleton card matching Store Order cards in MyOrdersScreen.
class ObparkOrderCardSkeleton extends StatelessWidget {
  const ObparkOrderCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3EAE6)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ObparkShimmerBox(width: 118, height: 16, borderRadius: 6),
              SizedBox(width: 8),
              ObparkShimmerBox(width: 64, height: 20, borderRadius: 6),
              Spacer(),
              ObparkShimmerBox(width: 56, height: 18, borderRadius: 6),
            ],
          ),
          SizedBox(height: 8),
          ObparkShimmerBox(width: 135, height: 12, borderRadius: 5),
          SizedBox(height: 12),
          ObparkShimmerBox(height: 58, borderRadius: 10),
          SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: ObparkShimmerBox(height: 40, borderRadius: 10)),
              SizedBox(width: 8),
              Expanded(child: ObparkShimmerBox(height: 40, borderRadius: 10)),
              SizedBox(width: 8),
              Expanded(child: ObparkShimmerBox(height: 40, borderRadius: 10)),
            ],
          ),
        ],
      ),
    );
  }
}
