import 'dart:ui';
import 'package:flutter/material.dart';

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
      customBarrierColor ?? const Color(0xFF263431).withValues(alpha: 0.14);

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
                      startHeight: 66.0,
                      radius: 28.0,
                    ),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withValues(alpha: 0.86),
                              Colors.white.withValues(alpha: 0.72),
                              const Color(0xFFEAF2EF).withValues(alpha: 0.80),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.88),
                            width: 1.3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF263431)
                                  .withValues(alpha: 0.10),
                              blurRadius: 24,
                              offset: const Offset(0, 8),
                            ),
                          ],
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
