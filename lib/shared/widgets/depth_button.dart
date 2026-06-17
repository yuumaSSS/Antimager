import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';

/// A chunky, gamified button with a "press down" effect: the colored bottom
/// border shrinks and the button shifts down when tapped (PRD §8).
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
    final base = widget.color ?? theme.colorScheme.primary;
    final fg = widget.foregroundColor ?? theme.colorScheme.onPrimary;
    final enabled = widget._enabled;

    final bg = enabled ? base : theme.disabledColor.withValues(alpha: 0.3);
    final border = Color.alphaBlend(Colors.black.withValues(alpha: 0.22), bg);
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
        transform: Matrix4.translationValues(0, pressed ? AppSpacing.depth : 0, 0),
        width: widget.expand ? double.infinity : null,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border(
            bottom: BorderSide(
              color: border,
              width: pressed ? 0 : AppSpacing.depth,
            ),
          ),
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
