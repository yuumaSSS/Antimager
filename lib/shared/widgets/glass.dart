import 'dart:ui';

import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// A frosted "liquid glass" surface: a backdrop blur, a translucent gradient
/// fill, a bright top-edge highlight, and a soft drop shadow.
///
/// Use for hero surfaces (header cards, panels) where the premium frosted look
/// matters. Blur is moderately expensive, so prefer this for a handful of
/// surfaces rather than every list item.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.borderRadius,
    this.blur = 18,
    this.onTap,
    this.tint,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final double blur;
  final VoidCallback? onTap;

  /// Optional accent tint blended into the glass fill.
  final Color? tint;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.radius);

    final highlight = Colors.white.withValues(alpha: dark ? 0.10 : 0.55);
    final lowlight = Colors.white.withValues(alpha: dark ? 0.03 : 0.22);

    Widget content = ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.alphaBlend(
                  (tint ?? Colors.white).withValues(alpha: tint != null ? 0.22 : 0),
                  highlight,
                ),
                lowlight,
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: dark ? 0.16 : 0.6),
              width: 1.2,
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );

    if (onTap != null) {
      content = Stack(
        children: [
          content,
          Positioned.fill(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: radius,
                onTap: onTap,
              ),
            ),
          ),
        ],
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.32 : 0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: content,
    );
  }
}

/// Builds a glass [AppBar]: transparent, with a blurred, translucent
/// `flexibleSpace` so content scrolling underneath is frosted.
AppBar glassAppBar({
  required Widget title,
  List<Widget>? actions,
  Widget? leading,
  PreferredSizeWidget? bottom,
  bool centerTitle = false,
}) {
  return AppBar(
    title: title,
    actions: actions,
    leading: leading,
    bottom: bottom,
    centerTitle: centerTitle,
    backgroundColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    surfaceTintColor: Colors.transparent,
    flexibleSpace: const _GlassBar(),
  );
}

/// The frosted strip painted behind a glass app bar (covers the status-bar
/// inset too, since it fills the whole `flexibleSpace`).
class _GlassBar extends StatelessWidget {
  const _GlassBar();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withValues(alpha: dark ? 0.10 : 0.55),
                Colors.white.withValues(alpha: dark ? 0.02 : 0.28),
              ],
            ),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: dark ? 0.12 : 0.5),
                width: 0.8,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
