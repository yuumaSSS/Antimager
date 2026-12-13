import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';

/// A selectively tactile card surface:
/// - **Interactive cards** (with [onTap] / [onDoubleTap] / [onLongPress]) wear
///   a crisp outline and a restrained Duolingo-style 3D bottom lip; pressing
///   physically pushes the card down into its lip.
/// - **Static / info cards** stay clean and flat with a subtle border and
///   whisper shadow so dense screens remain calm and comfortable to read.
class DepthCard extends StatefulWidget {
  const DepthCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.onDoubleTap,
    this.onLongPress,
    this.depth = AppSpacing.cardDepth,
    this.radius = AppSpacing.radius,
  });

  final Widget child;
  final Color? color;

  /// Optional accent tint for the border and tactile bottom lip (e.g. a
  /// quadrant, tracker category, or daily-plan colour).
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// When set, single taps are delivered after the double-tap window — only
  /// give this to cards that really need a second gesture.
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;

  /// Bottom-lip thickness for interactive cards (defaults to
  /// [AppSpacing.cardDepth]).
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
    final onTap = widget.onTap;
    final radius = widget.radius;
    final borderRadius = BorderRadius.circular(radius);

    // Explicit [color]s (accent tints) paint over the base surface so
    // translucent tints from call sites still land on a solid fill.
    final baseSurface = AppColors.surface(dark);
    final surface = widget.color == null
        ? baseSurface
        : Color.alphaBlend(widget.color!, baseSurface);

    final accent = widget.borderColor;
    final border = accent == null
        ? AppColors.outline(dark)
        : Color.alphaBlend(
            accent.withValues(alpha: dark ? 0.50 : 0.42),
            AppColors.outline(dark),
          );

    final enabled = onTap != null ||
        widget.onDoubleTap != null ||
        widget.onLongPress != null;
    final pressed = _pressed && enabled;
    final lipDepth = enabled ? widget.depth : 0.0;

    final lipColor = accent == null
        ? AppColors.lip(dark)
        : Color.alphaBlend(
            accent.withValues(alpha: dark ? 0.58 : 0.50),
            AppColors.lip(dark),
          );

    return Padding(
      // Reserve room for the 3D bottom lip so grids and lists never clip it.
      padding: EdgeInsets.only(bottom: lipDepth),
      child: AnimatedContainer(
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        transform: Matrix4.translationValues(0, pressed ? lipDepth : 0, 0),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: borderRadius,
          border: Border.all(
            color: border,
            width: AppSpacing.line,
          ),
          boxShadow: enabled
              ? (pressed
                  ? const []
                  : [
                      BoxShadow(
                        color: lipColor,
                        offset: Offset(0, lipDepth),
                        blurRadius: 0,
                      ),
                    ])
              : [
                  BoxShadow(
                    color: AppColors.shadow(dark),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: -6,
                  ),
                ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap == null
                ? null
                : () {
                    HapticFeedback.selectionClick();
                    onTap();
                  },
            onDoubleTap: widget.onDoubleTap,
            onLongPress: widget.onLongPress == null
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    widget.onLongPress!();
                  },
            onHighlightChanged:
                enabled ? (v) => setState(() => _pressed = v) : null,
            borderRadius: borderRadius,
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}
