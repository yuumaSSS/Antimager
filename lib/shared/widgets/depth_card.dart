import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';

/// A neo-brutalist "sticker" card: solid fill, ink outline, and a hard offset
/// shadow (PRD §8). Tappable cards press *into* their shadow — the card slides
/// to the shadow's position and the shadow disappears — for a chunky, tactile
/// feel (cheap: only the pressed card animates).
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
    this.depth = AppSpacing.depth,
    this.radius = AppSpacing.radius,
  });

  final Widget child;
  final Color? color;

  /// Accent for the hard shadow block (defaults to ink).
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// When set, single taps are delivered after the double-tap window — only
  /// give this to cards that really need a second gesture.
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;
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
    final depth = widget.depth;
    final radius = widget.radius;

    // Explicit [color]s (accent tints) paint over the warm paper base so
    // translucent tints from call sites still land on a solid surface.
    final surface = widget.color == null
        ? AppColors.surface(dark)
        : Color.alphaBlend(widget.color!, AppColors.surface(dark));
    final shadow = widget.borderColor ?? AppColors.shadow(dark);

    final enabled = onTap != null ||
        widget.onDoubleTap != null ||
        widget.onLongPress != null;
    final pressed = _pressed && enabled;

    return Material(
      color: Colors.transparent,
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
        borderRadius: BorderRadius.circular(radius),
        child: AnimatedContainer(
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          transform: Matrix4.translationValues(
              pressed ? depth : 0, pressed ? depth : 0, 0),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(
              color: AppColors.outline(dark),
              width: AppSpacing.line,
            ),
            boxShadow: pressed
                ? const []
                : [
                    BoxShadow(
                      color: shadow,
                      offset: Offset(depth, depth),
                    ),
                  ],
          ),
          padding: widget.padding,
          child: widget.child,
        ),
      ),
    );
  }
}
