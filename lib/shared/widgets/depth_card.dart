import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// A card with a thick colored "bottom border" that gives the layered, 3D
/// depth look of Duolingo cards (PRD §8).
class DepthCard extends StatelessWidget {
  const DepthCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.depth = AppSpacing.depth,
    this.radius = AppSpacing.radius,
  });

  final Widget child;
  final Color? color;

  /// The accent color used for the depth border (defaults to a darker shade
  /// of [color] or the theme outline).
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double depth;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;

    // Default surface is translucent so the liquid-glass ambient backdrop
    // bleeds through (a cheap, blur-free glassy fill for list cards). Explicit
    // [color]s (accent tints) are honoured as given.
    final surface = color ??
        Colors.white.withValues(alpha: dark ? 0.07 : 0.62);
    final border = borderColor ??
        Color.alphaBlend(
          Colors.black.withValues(alpha: 0.12),
          color ?? theme.colorScheme.surfaceContainerHighest,
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          decoration: BoxDecoration(
            // A faint top highlight over the translucent surface gives the
            // glassy sheen without a (non-uniform) border.
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.alphaBlend(
                  Colors.white.withValues(alpha: dark ? 0.10 : 0.30),
                  surface,
                ),
                surface,
              ],
            ),
            borderRadius: BorderRadius.circular(radius),
            // Bottom-only "depth" border (Duolingo-style), uniform per side.
            border: Border(bottom: BorderSide(color: border, width: depth)),
          ),
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
