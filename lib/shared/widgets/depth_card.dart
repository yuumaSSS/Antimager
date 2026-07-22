import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/theme/app_spacing.dart';

/// A minimalist card surface: flat fill, a single hairline border and a whisper
/// of soft shadow. Tappable cards give a restrained press response — a gentle
/// scale-down — instead of the old sticker "press into shadow" slide.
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

  /// Optional tint for the hairline border (e.g. a quadrant's grayscale tone).
  final Color? borderColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// When set, single taps are delivered after the double-tap window — only
  /// give this to cards that really need a second gesture.
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;

  /// Retained for API compatibility; unused now that shadows are soft/uniform.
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

    // Explicit [color]s (accent tints) paint over the base surface so
    // translucent tints from call sites still land on a solid fill.
    final surface = widget.color == null
        ? AppColors.surface(dark)
        : Color.alphaBlend(widget.color!, AppColors.surface(dark));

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
        child: AnimatedScale(
          scale: pressed ? 0.985 : 1,
          duration: AppMotion.fast,
          curve: AppMotion.standard,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: widget.borderColor ?? AppColors.outline(dark),
                width: AppSpacing.line,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.shadow(dark),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                  spreadRadius: -8,
                ),
              ],
            ),
            child: Padding(padding: widget.padding, child: widget.child),
          ),
        ),
      ),
    );
  }
}
