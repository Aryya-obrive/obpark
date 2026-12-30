import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:ob_park/core/theme/app_colors.dart';

/// Global progress (0.0 -> 1.0) synced with active Liquid Glass modal sheets
/// when launched from inside [ObparkNavScope].
final ValueNotifier<double> navMorphProgress = ValueNotifier<double>(0.0);

/// Scope around the main tab shell so [showLiquidGlassBottomSheet] knows
/// whether the floating bottom navigation bar is currently visible.
class ObparkNavScope extends InheritedWidget {
  final bool isNavVisible;

  const ObparkNavScope({
    super.key,
    required this.isNavVisible,
    required super.child,
  });

  static ObparkNavScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ObparkNavScope>();
  }

  @override
  bool updateShouldNotify(ObparkNavScope oldWidget) {
    return oldWidget.isNavVisible != isNavVisible;
  }
}

/// Presents a floating iOS-style Liquid Glass modal bottom sheet that extends
/// vertically from the floating navbar at 60fps via [CustomClipper<RRect>].
Future<T?> showLiquidGlassBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool useSafeArea = false,
  Color? backgroundColor,
  ShapeBorder? shape,
  BoxConstraints? constraints,
  Color? barrierColor,
}) {
  final bool hasNavBar =
      ObparkNavScope.maybeOf(context)?.isNavVisible ?? false;

  return Navigator.of(context, rootNavigator: false).push<T>(
    _LiquidGlassSheetRoute<T>(
      builder: builder,
      hasNavBar: hasNavBar,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      customBarrierColor: barrierColor,
      customConstraints: constraints,
    ),
  );
}

class _LiquidGlassSheetRoute<T> extends PopupRoute<T> {
  final WidgetBuilder builder;
  final bool hasNavBar;
  final bool isDismissible;
  final bool enableDrag;
  final Color? customBarrierColor;
  final BoxConstraints? customConstraints;
  final String _barrierLabel;

  _LiquidGlassSheetRoute({
    required this.builder,
    required this.hasNavBar,
    required this.isDismissible,
    required this.enableDrag,
    required String barrierLabel,
    this.customBarrierColor,
    this.customConstraints,
  }) : _barrierLabel = barrierLabel;

  @override
  Color get barrierColor =>
      customBarrierColor ?? const Color(0xFF263431).withValues(alpha: 0.10);

  @override
  bool get barrierDismissible => isDismissible;

  @override
  String get barrierLabel => _barrierLabel;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 340);

  @override
  Duration get reverseTransitionDuration => const Duration(milliseconds: 250);

  void _syncMorph() {
    if (!hasNavBar) return;
    final anim = animation;
    if (anim != null) {
      navMorphProgress.value = anim.value.clamp(0.0, 1.0);
    }
  }

  @override
  TickerFuture didPush() {
    if (hasNavBar) {
      animation?.addListener(_syncMorph);
    }
    return super.didPush();
  }

  @override
  void dispose() {
    animation?.removeListener(_syncMorph);
    if (hasNavBar && navMorphProgress.value != 0.0) {
      navMorphProgress.value = 0.0;
    }
    super.dispose();
  }

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) {
    return builder(context);
  }

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final mq = MediaQuery.of(context);
    final padding = mq.padding;
    final viewInsets = mq.viewInsets;
    final screenHeight = mq.size.height;

    final double bottomMargin = viewInsets.bottom > 0
        ? viewInsets.bottom + 10.0
        : padding.bottom + 10.0;
    final double maxHeight =
        (screenHeight - bottomMargin - padding.top - 16.0).clamp(
      180.0,
      screenHeight,
    );

    final curvedAnim = CurvedAnimation(
      parent: animation,
      curve: const Cubic(0.22, 1.0, 0.36, 1.0),
      reverseCurve: Curves.easeInCubic,
    );

    return AnimatedBuilder(
      animation: curvedAnim,
      builder: (context, _) {
        final double t = curvedAnim.value.clamp(0.0, 1.0);
        final double horizontalMargin =
            hasNavBar ? (14.0 - 2.0 * t) : 12.0;
        final double contentOpacity = ((t - 0.16) / 0.84).clamp(0.0, 1.0);
        final double contentOffsetY = (1.0 - contentOpacity) * 10.0;
        final double glassOpacity =
            hasNavBar ? 1.0 : (t * 2.2).clamp(0.0, 1.0);

        return Align(
          alignment: Alignment.bottomCenter,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              horizontalMargin,
              0,
              horizontalMargin,
              bottomMargin,
            ),
            child: RepaintBoundary(
              child: Opacity(
                opacity: glassOpacity,
                child: ConstrainedBox(
                  constraints: customConstraints?.copyWith(
                        maxHeight: maxHeight,
                      ) ??
                      BoxConstraints(maxHeight: maxHeight),
                  child: ClipRRect(
                    clipper: _NavbarMorphRRectClipper(
                      progress: t,
                      startHeight: 64.0,
                      radius: 16.0,
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        width: double.infinity,
                        decoration: AppColors.liquidGlassDecoration(
                          borderRadius: 16,
                        ),
                        child: RepaintBoundary(
                          child: Opacity(
                            opacity: contentOpacity,
                            child: Transform.translate(
                              offset: Offset(0, contentOffsetY),
                              child: Material(
                                type: MaterialType.transparency,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (enableDrag)
                                      GestureDetector(
                                        behavior: HitTestBehavior.opaque,
                                        onVerticalDragEnd: (details) {
                                          if ((details.primaryVelocity ?? 0) >
                                              300) {
                                            Navigator.of(context).maybePop();
                                          }
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                            top: 10,
                                            bottom: 4,
                                          ),
                                          child: Container(
                                            width: 38,
                                            height: 4,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF263431)
                                                  .withValues(alpha: 0.18),
                                              borderRadius:
                                                  BorderRadius.circular(99),
                                            ),
                                          ),
                                        ),
                                      ),
                                    Flexible(child: child),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Zero-relayout vertical morph clipper that expands upward from the floating
/// navbar's exact 66px height and 28px corner radius into the full popup card.
class _NavbarMorphRRectClipper extends CustomClipper<RRect> {
  final double progress;
  final double startHeight;
  final double radius;

  const _NavbarMorphRRectClipper({
    required this.progress,
    required this.startHeight,
    required this.radius,
  });

  @override
  RRect getClip(Size size) {
    final double effectiveStart = startHeight.clamp(0.0, size.height);
    final double top = (size.height - effectiveStart) * (1.0 - progress);
    return RRect.fromLTRBR(
      0.0,
      top,
      size.width,
      size.height,
      Radius.circular(radius),
    );
  }

  @override
  bool shouldReclip(_NavbarMorphRRectClipper oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.startHeight != startHeight ||
        oldDelegate.radius != radius;
  }
}

/// Anchored Liquid Glass dropdown/menu that blooms directly out of a tapped
/// control ([anchorKey]) on screens that have no floating bottom navbar.
/// Automatically opens downward or upward based on available viewport space.
Future<T?> showAnchoredGlassMenu<T>({
  required BuildContext context,
  required GlobalKey anchorKey,
  required WidgetBuilder builder,
  double maxHeight = 420.0,
  double minWidth = 220.0,
  double horizontalInset = 16.0,
  bool useBlur = true,
  BoxDecoration? surfaceDecoration,
}) {
  final screenSize = MediaQuery.of(context).size;
  final mqPadding = MediaQuery.of(context).padding;
  Rect sourceRect = Rect.fromLTWH(
    horizontalInset,
    mqPadding.top + 80,
    screenSize.width - horizontalInset * 2,
    56,
  );

  final renderObj = anchorKey.currentContext?.findRenderObject();
  if (renderObj is RenderBox && renderObj.hasSize) {
    final topLeft = renderObj.localToGlobal(Offset.zero);
    sourceRect = topLeft & renderObj.size;
  }

  return Navigator.of(context).push<T>(
    PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: const Color(0xFF263431).withValues(alpha: 0.10),
      transitionDuration: const Duration(milliseconds: 300),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (routeCtx, animation, _) {
        final mq = MediaQuery.of(routeCtx);
        final bottomInset = mq.viewInsets.bottom;
        final safeBottom =
            bottomInset > 0 ? bottomInset + 12.0 : mq.padding.bottom + 14.0;
        final safeTop = mq.padding.top + 12.0;

        final double spaceBelow =
            mq.size.height - safeBottom - sourceRect.top;
        final double spaceAbove = sourceRect.bottom - safeTop;
        final bool openDownward = spaceBelow >= 230.0 || spaceBelow >= spaceAbove;

        final double availableHeight = openDownward ? spaceBelow : spaceAbove;
        final double resolvedHeight =
            availableHeight.clamp(160.0, maxHeight);

        final double resolvedLeft =
            sourceRect.left.clamp(horizontalInset, mq.size.width - minWidth - horizontalInset);
        final double resolvedRight = (mq.size.width - sourceRect.right)
            .clamp(horizontalInset, mq.size.width - resolvedLeft - minWidth);
        final double targetLeft = horizontalInset < resolvedLeft ? resolvedLeft : horizontalInset;
        final double targetWidth =
            (mq.size.width - targetLeft - resolvedRight).clamp(minWidth, mq.size.width - horizontalInset * 2);

        final Rect targetRect = openDownward
            ? Rect.fromLTWH(
                targetLeft,
                sourceRect.top,
                targetWidth,
                resolvedHeight,
              )
            : Rect.fromLTWH(
                targetLeft,
                (sourceRect.bottom - resolvedHeight).clamp(safeTop, mq.size.height - resolvedHeight - safeBottom),
                targetWidth,
                resolvedHeight,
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
            final double contentOpacity = ((t - 0.18) / 0.82).clamp(0.0, 1.0);
            final double glassOpacity = (t * 2.8).clamp(0.0, 1.0);

            return Stack(
              children: [
                Positioned.fromRect(
                  rect: rect,
                  child: RepaintBoundary(
                    child: Opacity(
                      opacity: glassOpacity,
                      child: Material(
                        type: MaterialType.transparency,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: useBlur
                              ? BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                                  child: Container(
                                    decoration: surfaceDecoration ??
                                        AppColors.liquidGlassDecoration(
                                          borderRadius: 14,
                                        ),
                                    child: Opacity(
                                      opacity: contentOpacity,
                                      child: child,
                                    ),
                                  ),
                                )
                              : Container(
                                  decoration: surfaceDecoration ??
                                      AppColors.claymorphicDecoration(
                                        borderRadius: 14,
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
          child: builder(routeCtx),
        );
      },
      transitionsBuilder: (_, __, ___, child) => child,
    ),
  );
}
