import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A warm, friendly pill showing a point value with a star/accent glyph.
/// Softly tinted with [color] (warm gold by default) and framed by a crisp
/// outline so it reads effortlessly in both light and dark modes.
class PointsBadge extends StatelessWidget {
  const PointsBadge({
    super.key,
    required this.points,
    this.icon = Icons.star_rounded,
    this.color = AppColors.accent,
    this.compact = false,
  });

  final int points;
  final IconData icon;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final scheme = theme.colorScheme;

    final fill = Color.alphaBlend(
      color.withValues(alpha: dark ? 0.18 : 0.12),
      AppColors.surface(dark),
    );
    final border = Color.alphaBlend(
      color.withValues(alpha: dark ? 0.45 : 0.36),
      AppColors.outline(dark),
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppSpacing.pill),
        border: Border.all(color: border, width: AppSpacing.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 16 : 19, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$points',
            style: (compact
                    ? theme.textTheme.labelLarge
                    : theme.textTheme.titleMedium)
                ?.copyWith(
              fontWeight: FontWeight.w800,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
