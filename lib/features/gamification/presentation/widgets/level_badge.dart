import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../providers/gamification_providers.dart';

/// Compact "Lv N" chip with a circular progress ring, for the dashboard.
class LevelBadge extends ConsumerWidget {
  const LevelBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final level = ref.watch(levelProvider);
    final primary = theme.colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: primary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: level.progress,
                  strokeWidth: 3,
                  backgroundColor: primary.withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation(primary),
                ),
                Icon(Icons.star_rounded, size: 11, color: primary),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'Lv ${level.level}',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: primary,
            ),
          ),
        ],
      ),
    );
  }
}

/// Fuller level card with a linear progress bar and "x / y to level n" caption,
/// for the statistics screen.
class LevelProgressCard extends ConsumerWidget {
  const LevelProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final level = ref.watch(levelProvider);
    final primary = theme.colorScheme.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.military_tech_rounded, color: AppColors.accent),
            const SizedBox(width: AppSpacing.sm),
            Text(
              l.levelTitle(level.level),
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          child: LinearProgressIndicator(
            value: level.progress,
            minHeight: 10,
            backgroundColor: primary.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(primary),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          level.isMaxLevel
              ? l.maxLevelReached
              : l.levelProgress(
                  level.pointsIntoLevel,
                  level.pointsForLevel,
                  level.level + 1,
                ),
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}
