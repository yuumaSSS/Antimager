import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A minimalist pill showing a point value with a glyph. A subtle filled chip
/// with a hairline border — monochrome, readable in both modes. The [color]
/// param is kept for API compatibility but only lightly tints the fill.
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
      color.withValues(alpha: dark ? 0.14 : 0.08),
      scheme.surfaceContainerHigh,
    );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outline(dark), width: AppSpacing.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 16 : 18, color: scheme.onSurface),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$points',
            style: (compact
                    ? theme.textTheme.labelLarge
                    : theme.textTheme.titleMedium)
                ?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
