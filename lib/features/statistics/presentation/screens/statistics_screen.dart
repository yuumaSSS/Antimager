import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tab_visits.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/depth_card.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../../achievements/domain/achievement_catalog.dart';
import '../../../achievements/presentation/providers/achievement_providers.dart';
import '../../../achievements/presentation/screens/achievements_screen.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../gamification/presentation/widgets/level_badge.dart';
import '../../../gamification/presentation/widgets/streak_freeze_card.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../domain/entities/weekly_statistics.dart';
import '../providers/statistics_providers.dart';
import '../widgets/weekly_bar_chart.dart';

/// Statistics dashboard: streak, weekly completions and quadrant distribution
/// (PRD §6.8).
class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(weeklyStatisticsProvider);
    final streak = ref.watch(effectiveStreakProvider);
    final userStats = ref.watch(userStatsProvider).valueOrNull;
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: glassAppBar(
        // Showcase the title (top-anchored, always present) so the tour tooltip
        // stays inside the safe area rather than spanning the whole body.
        title: tourStep(
          context,
          key: TourKeys.stats,
          title: l.tourStatsTitle,
          description: l.tourStatsBody,
          tooltipPosition: TooltipPosition.bottom,
          child: Text(l.statistics),
        ),
      ),
      body: SafeArea(
        child: AsyncValueView<WeeklyStatistics>(
          value: statsAsync,
          data: (stats) {
            // Folding the visit count into the PopIn keys remounts them, so
            // the entrance replays every time this tab is opened.
            final visit = ref.watch(tabVisitProvider(AppTabs.stats));
            Duration stagger(int i) => Duration(milliseconds: 40 * i);

            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                PopIn(
                  key: ValueKey('stats-level-$visit'),
                  child: const DepthCard(child: LevelProgressCard()),
                ),
                const SizedBox(height: AppSpacing.md),
                PopIn(
                  key: ValueKey('stats-streaks-$visit'),
                  delay: stagger(1),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_rounded,
                          color: AppColors.streak,
                          value: '$streak',
                          label: l.dayStreak,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.emoji_events_rounded,
                          color: AppColors.accent,
                          value: '${userStats?.longestStreak ?? 0}',
                          label: l.bestStreak,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PopIn(
                  key: ValueKey('stats-week-$visit'),
                  delay: stagger(2),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.event_available_rounded,
                          color: AppColors.success,
                          value: '${stats.planDoneThisWeek}',
                          label: l.planDoneThisWeekLabel,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.star_rounded,
                          color: AppColors.primary,
                          value: '${stats.pointsThisWeek}',
                          label: l.pointsThisWeekLabel,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PopIn(
                  key: ValueKey('stats-freeze-$visit'),
                  delay: stagger(3),
                  child: const StreakFreezeCard(),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(l.planCompletedLast7Days,
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                PopIn(
                  key: ValueKey('stats-bars-$visit'),
                  delay: stagger(4),
                  child: DepthCard(
                    child: WeeklyBarChart(data: stats.planDailyCompletions),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(l.planWeekCompletionTitle,
                    style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.md),
                PopIn(
                  key: ValueKey('stats-plan-week-$visit'),
                  delay: stagger(5),
                  child: _PlanWeekCard(stats: stats),
                ),
                const SizedBox(height: AppSpacing.xl),
                PopIn(
                  key: ValueKey('stats-achievements-$visit'),
                  delay: stagger(6),
                  child: const _AchievementsTile(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// This week's plan completion: percentage, progress bar and done/total ratio.
class _PlanWeekCard extends StatelessWidget {
  const _PlanWeekCard({required this.stats});

  final WeeklyStatistics stats;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    if (stats.planTotalThisWeek == 0) {
      return DepthCard(
        borderColor: AppColors.primary,
        child: Row(
          children: [
            const Icon(Icons.event_note_rounded, color: AppColors.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(l.planWeekEmpty, style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      );
    }

    final rate = stats.planCompletionRate;
    return DepthCard(
      borderColor: AppColors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${(rate * 100).round()}%',
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            child: LinearProgressIndicator(
              value: rate,
              minHeight: 10,
              color: AppColors.primary,
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l.planWeekRatio(stats.planDoneThisWeek, stats.planTotalThisWeek),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tappable card linking to the full achievements grid, with a count.
class _AchievementsTile extends ConsumerWidget {
  const _AchievementsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final unlocked = ref.watch(unlockedAchievementIdsProvider).length;
    final total = AchievementCatalog.all.length;

    return DepthCard(
      borderColor: AppColors.accent,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const AchievementsScreen()),
      ),
      child: Row(
        children: [
          const Icon(Icons.emoji_events_rounded, color: AppColors.accent),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.achievementsTitle,
                    style: theme.textTheme.titleMedium),
                Text(
                  l.achievementsProgress(unlocked, total),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DepthCard(
      borderColor: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: theme.textTheme.headlineMedium),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
