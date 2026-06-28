import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';

/// A card with a thick colored "bottom border" that gives the layered, 3D
/// depth look of Duolingo cards (PRD §8). Tappable cards gently scale down on
/// press for tactile feedback (cheap — only the pressed card animates).
class DepthCard extends StatefulWidget {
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
  State<DepthCard> createState() => _DepthCardState();
}

class _DepthCardState extends State<DepthCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final color = widget.color;
    final padding = widget.padding;
    final onTap = widget.onTap;
    final depth = widget.depth;
    final radius = widget.radius;
    final borderColor = widget.borderColor;
    final child = widget.child;

    // Default surface is translucent so the liquid-glass ambient backdrop
    // bleeds through (a cheap, blur-free glassy fill for list cards). Explicit
    // [color]s (accent tints) are honoured as given.
    final surface = color ??
        Colors.white.withValues(alpha: dark ? 0.11 : 0.62);
    final border = borderColor ??
        Color.alphaBlend(
          Colors.black.withValues(alpha: 0.12),
          color ?? theme.colorScheme.surfaceContainerHighest,
        );

    final enabled = onTap != null;

    return AnimatedScale(
      scale: _pressed && enabled ? 0.97 : 1.0,
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
          onHighlightChanged:
              enabled ? (v) => setState(() => _pressed = v) : null,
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
                  Colors.white.withValues(alpha: dark ? 0.14 : 0.30),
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
      ),
    );
  }
}
