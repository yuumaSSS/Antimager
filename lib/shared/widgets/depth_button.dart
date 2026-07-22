import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A solid minimalist button: filled with the foreground ink (black on white /
/// white on black), no border, a soft lift shadow. Pressing gently scales it
/// down instead of the old sticker "press into shadow" slide.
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
        : theme.colorScheme.onSurface.withValues(alpha: 0.12);
    final fgColor = enabled
        ? fg
        : theme.colorScheme.onSurface.withValues(alpha: 0.38);
    final pressed = _pressed && enabled;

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
              widget.onPressed!();
            },
      child: AnimatedScale(
        scale: pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          width: widget.expand ? double.infinity : null,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppSpacing.pill),
            boxShadow: enabled
                ? [
                    BoxShadow(
                      color: AppColors.shadow(dark),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                      spreadRadius: -6,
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
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
