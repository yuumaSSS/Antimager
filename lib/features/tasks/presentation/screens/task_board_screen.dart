import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/pop_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tab_visits.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../../../shared/widgets/points_badge.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../gamification/presentation/widgets/level_badge.dart';
import '../../../gamification/presentation/widgets/streak_flame.dart';
import '../../domain/entities/quadrant.dart';
import '../providers/task_providers.dart';
import '../widgets/quadrant_card.dart';
import 'quadrant_tasks_screen.dart';
import 'task_agenda_screen.dart';
import 'task_form_screen.dart';
import 'task_search_screen.dart';

/// The home tab: the Eisenhower matrix board with the 4 quadrants and the
/// user's points/streak summary (PRD §7 Task Board).
class TaskBoardScreen extends ConsumerWidget {
  const TaskBoardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final counts = ref.watch(quadrantCountsProvider);
    final points = ref.watch(totalPointsProvider);
    final streak = ref.watch(effectiveStreakProvider);
    // Folding the visit count into the PopIn keys remounts them, so the
    // entrance replays every time this tab is opened.
    final visit = ref.watch(tabVisitProvider(AppTabs.tasks));

    // Staggered so the board assembles like stickers being placed one by one.
    Widget quadrantCard(Quadrant q) => PopIn(
      key: ValueKey('board-q${q.index}-$visit'),
      delay: Duration(milliseconds: 60 + 50 * q.index),
      child: QuadrantCard(
        quadrant: q,
        count: counts[q] ?? 0,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => QuadrantTasksScreen(quadrant: q)),
        ),
      ),
    );

    return Scaffold(
      appBar: glassAppBar(
        title: Text(l.myTasks),
        actions: [
          tourStep(
            context,
            key: TourKeys.organize,
            title: l.tourOrganizeTitle,
            description: l.tourOrganizeBody,
            tooltipPosition: TooltipPosition.bottom,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.event_note_rounded),
                  tooltip: l.agendaTitle,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TaskAgendaScreen()),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  tooltip: l.searchAndFilter,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const TaskSearchScreen()),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: tourStep(
        context,
        key: TourKeys.addTask,
        title: l.tourAddTitle,
        description: l.tourAddBody,
        // The FAB hugs the bottom edge; force the tooltip above it so it never
        // overlaps the phone's system navigation bar.
        tooltipPosition: TooltipPosition.top,
        targetShape: const StadiumBorder(),
        child: FloatingActionButton.extended(
          heroTag: 'fab_task_board',
          onPressed: () => Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const TaskFormScreen())),
          icon: const Icon(Icons.add),
          label: Text(l.newTask),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              tourStep(
                context,
                key: TourKeys.summary,
                title: l.tourSummaryTitle,
                description: l.tourSummaryBody,
                // Near the top — drop the tooltip below, clear of the app bar.
                tooltipPosition: TooltipPosition.bottom,
                child: PopIn(
                  key: ValueKey('board-summary-$visit'),
                  child: _SummaryRow(points: points, streak: streak),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 0.95,
                  children: [
                    for (final q in Quadrant.values)
                      // Showcase one (top-left) card rather than the whole grid:
                      // a compact target keeps the tooltip clear of the top
                      // safe area, with the tooltip dropped below it.
                      if (q == Quadrant.values.first)
                        tourStep(
                          context,
                          key: TourKeys.quadrants,
                          title: l.tourQuadrantsTitle,
                          description: l.tourQuadrantsBody,
                          tooltipPosition: TooltipPosition.bottom,
                          child: quadrantCard(q),
                        )
                      else
                        quadrantCard(q),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.points, required this.streak});

  final int points;
  final int streak;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassContainer(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      child: Row(
        children: [
          PointsBadge(points: points),
          const SizedBox(width: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.streak.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreakFlame(streak: streak, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '$streak',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.streak,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          const LevelBadge(),
        ],
      ),
    );
  }
}
