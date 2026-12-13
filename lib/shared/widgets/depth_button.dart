import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A Duolingo-inspired tactile 3D button: vibrant solid fill over a crisp,
/// darker bottom lip (`AppSpacing.depth`). Pressing smoothly pushes the button
/// down into its lip for a satisfying physical click without looking toy-like.
class DepthButton extends StatefulWidget {
  const DepthButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.foregroundColor,
    this.icon,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final Color? foregroundColor;
  final IconData? icon;
  final bool expand;

  bool get _enabled => onPressed != null;

  @override
  State<DepthButton> createState() => _DepthButtonState();
}

class _DepthButtonState extends State<DepthButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final base = widget.color ?? theme.colorScheme.primary;
    final fg = widget.foregroundColor ?? theme.colorScheme.onPrimary;
    final enabled = widget._enabled;

    final bg = enabled
        ? base
        : theme.colorScheme.surfaceContainerHighest;
    final fgColor = enabled
        ? fg
        : theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6);
    final lip = enabled ? AppColors.shadeLip(base, dark: dark) : null;
    final pressed = _pressed && enabled;
    const lipDepth = AppSpacing.depth;
    final radius = BorderRadius.circular(AppSpacing.radiusSm + 2);

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      // Also clear pressed here: if onTap opens a modal/route, onTapUp can be
      // swallowed and the button would otherwise stay stuck looking pressed.
      onTap: widget.onPressed == null
          ? null
          : () {
              if (_pressed) setState(() => _pressed = false);
              HapticFeedback.lightImpact();
              widget.onPressed!();
            },
      // Reserve space below for the 3D lip so parent clips never crop it.
      child: Padding(
        padding: const EdgeInsets.only(bottom: lipDepth),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 85),
          curve: Curves.easeOut,
          width: widget.expand ? double.infinity : null,
          transform: Matrix4.translationValues(0, pressed ? lipDepth : 0, 0),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: enabled
                ? null
                : Border.all(
                    color: AppColors.outline(dark),
                    width: AppSpacing.line,
                  ),
            boxShadow: enabled && !pressed
                ? [
                    BoxShadow(
                      color: lip!,
                      offset: const Offset(0, lipDepth),
                      blurRadius: 0,
                    ),
                  ]
                : const [],
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xl,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.icon != null) ...[
                Icon(widget.icon, color: fgColor, size: 20),
                const SizedBox(width: AppSpacing.sm),
              ],
              Text(
                widget.label,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: fgColor,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
