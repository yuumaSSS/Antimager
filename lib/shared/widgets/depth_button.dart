import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A chunky neo-brutalist button: solid candy fill, ink outline, hard offset
/// shadow. Pressing slides the button into its shadow (PRD §8).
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

    final bg = enabled ? base : theme.disabledColor.withValues(alpha: 0.3);
    final pressed = _pressed && enabled;

    return GestureDetector(
      onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
      onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
      // Also clear the pressed state here: if onTap opens a modal/route (e.g. the
      // recurring-plan "this day / all events" sheet), onTapUp can be swallowed
      // and the button would otherwise stay stuck looking pressed.
      onTap: widget.onPressed == null
          ? null
          : () {
              if (_pressed) setState(() => _pressed = false);
              widget.onPressed!();
            },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 70),
        transform: Matrix4.translationValues(
            pressed ? AppSpacing.depth : 0, pressed ? AppSpacing.depth : 0, 0),
        width: widget.expand ? double.infinity : null,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(
            color: AppColors.outline(dark),
            width: AppSpacing.line,
          ),
          boxShadow: pressed || !enabled
              ? const []
              : [
                  BoxShadow(
                    color: AppColors.shadow(dark),
                    offset: const Offset(AppSpacing.depth, AppSpacing.depth),
                  ),
                ],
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
              Icon(widget.icon, color: fg, size: 20),
              const SizedBox(width: AppSpacing.sm),
            ],
            Text(
              widget.label,
              style: theme.textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
