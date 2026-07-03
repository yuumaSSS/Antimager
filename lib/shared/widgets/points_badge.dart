import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

/// A pill showing a point value with a star glyph (PRD §8 — gamified accents).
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
    // Sticker pill: solid candy fill, ink outline, ink glyph + numeral.
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? AppSpacing.sm : AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.outline(dark), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: compact ? 16 : 18, color: AppColors.ink),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$points',
            style: (compact
                    ? theme.textTheme.labelLarge
                    : theme.textTheme.titleMedium)
                ?.copyWith(
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
