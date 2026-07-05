import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/tab_visits.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/glass_pickers.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../../achievements/presentation/achievement_notifier.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../gamification/presentation/widgets/streak_flame.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../domain/entities/plan_entry.dart';
import '../open_in_maps.dart';
import '../providers/daily_plan_providers.dart';
import '../widgets/plan_date_strip.dart';
import '../widgets/plan_entry_card.dart';
import '../widgets/plan_entry_form_sheet.dart';

/// The Daily Plan tab: pick a day, then build and read a beautiful time-blocked
/// plan for it. Entries can be added manually here or by the AI coach.
class DailyPlanScreen extends ConsumerWidget {
  const DailyPlanScreen({super.key});

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final date = ref.watch(selectedPlanDateProvider);
    final entriesAsync = ref.watch(planEntriesProvider(date));

    return Scaffold(
      appBar: glassAppBar(
        title: tourStep(
          context,
          key: TourKeys.plan,
          title: l.tourPlanTitle,
          description: l.tourPlanBody,
          tooltipPosition: TooltipPosition.bottom,
          child: Text(l.dailyPlanTitle),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: l.pickDate,
            onPressed: () => _pickDate(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_daily_plan',
        onPressed: () => showPlanEntryFormSheet(context, date: date),
        icon: const Icon(Icons.add),
        label: Text(l.addPlanEntry),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const PlanDateStrip(),
            Expanded(
              child: AsyncValueView<List<PlanEntry>>(
                value: entriesAsync,
                data: (entries) => _PlanBody(date: date, entries: entries),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate(BuildContext context, WidgetRef ref) async {
    final now = ref.read(clockProvider)();
    final today = _dayOnly(now);
    final selected = ref.read(selectedPlanDateProvider);
    final picked = await showGlassDatePicker(
      context: context,
      // No past days — a plan can only be for today or later.
      initialDate: selected.isBefore(today) ? today : selected,
      firstDate: today,
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null) {
      ref.read(selectedPlanDateProvider.notifier).state = _dayOnly(picked);
    }
  }
}

class _PlanBody extends ConsumerWidget {
  const _PlanBody({required this.date, required this.entries});

  final DateTime date;
  final List<PlanEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    // Folding the visit count into the PopIn keys remounts them, so the
    // entrance replays every time this tab is opened. Selecting another day
    // replays too (new entry ids), while ticking an entry keeps its key and
    // stays still.
    final visit = ref.watch(tabVisitProvider(AppTabs.plan));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        96, // clear the FAB
      ),
      children: [
        PopIn(
          key: ValueKey('plan-header-$visit'),
          child: _PlanHeader(date: date, entries: entries),
        ),
        const SizedBox(height: AppSpacing.lg),
        if (entries.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxl),
            child: PopIn(
              key: ValueKey('plan-empty-$visit'),
              delay: const Duration(milliseconds: 60),
              child: EmptyState(
                icon: Icons.event_note_rounded,
                title: l.planEmptyTitle,
                message: l.planEmptyHint,
              ),
            ),
          )
        else
          for (var i = 0; i < entries.length; i++)
            PopIn(
              key: ValueKey('plan-$visit-${entries[i].id}'),
              // Staggered like the task board; capped so a long day never
              // waits on its last blocks.
              delay: Duration(milliseconds: 60 + 40 * (i < 8 ? i : 8)),
              child: PlanEntryCard(
                entry: entries[i],
                isFirst: i == 0,
                isLast: i == entries.length - 1,
                onTap: () =>
                    _openEntry(context, ref, date, entries[i]),
                onToggleDone: () => _toggleDone(context, ref, entries[i]),
                onDoubleTap: entries[i].link == null ||
                        entries[i].link!.trim().isEmpty
                    ? null
                    : () => openPlanLink(context, entries[i].link!),
                onLongPress: entries[i].location == null
                    ? null
                    : () => openInGoogleMaps(context, entries[i].location!),
              ),
            ),
      ],
    );
  }

  Future<void> _toggleDone(
    BuildContext context,
    WidgetRef ref,
    PlanEntry entry,
  ) async {
    await ref.read(setPlanEntryDoneProvider).call(entry.id, !entry.done);
    // The plan drives the streak now, so completing it can unlock badges.
    if (context.mounted) await evaluateAchievements(context, ref);
  }

  Future<void> _openEntry(
    BuildContext context,
    WidgetRef ref,
    DateTime date,
    PlanEntry entry,
  ) async {
    final action = await showModalBottomSheet<_EntryAction>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _EntryActionsSheet(title: entry.title),
    );
    if (action == null || !context.mounted) return;
    switch (action) {
      case _EntryAction.edit:
        await showPlanEntryFormSheet(context, date: date, existing: entry);
      case _EntryAction.delete:
        await _deleteEntry(context, ref, entry);
    }
  }

  Future<void> _deleteEntry(
    BuildContext context,
    WidgetRef ref,
    PlanEntry entry,
  ) async {
    final l = AppLocalizations.of(context);

    if (entry.isRecurring) {
      // Recurring occurrence: ask whether to drop this day, this and following,
      // or the whole series.
      final scope = await showModalBottomSheet<_DeleteScope>(
        context: context,
        backgroundColor: Colors.transparent,
        builder: (_) => const _DeleteScopeSheet(),
      );
      if (scope == null || !context.mounted) return;
      final seriesId = entry.seriesId!;
      final date = entry.occurrenceDate ?? entry.date;
      final result = switch (scope) {
        _DeleteScope.thisDay =>
          await ref.read(deletePlanEntryProvider).call(entry.id),
        _DeleteScope.following =>
          await ref.read(deletePlanSeriesProvider).endFrom(seriesId, date),
        _DeleteScope.series =>
          await ref.read(deletePlanSeriesProvider).all(seriesId),
      };
      if (context.mounted) _reportDelete(context, result);
      return;
    }

    final ok = await showConfirmDialog(
      context,
      title: l.planDeleteConfirm,
      message: entry.title,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (ok) {
      final result = await ref.read(deletePlanEntryProvider).call(entry.id);
      if (context.mounted) _reportDelete(context, result);
    }
  }

  /// Surfaces a delete failure so a no-op never looks like a silent bug.
  void _reportDelete(BuildContext context, Result<void> result) {
    if (result case FailureResult(:final failure)) {
      showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error);
    }
  }
}

enum _EntryAction { edit, delete }

enum _DeleteScope { thisDay, following, series }

/// Asks how far a delete on a recurring occurrence should reach.
class _DeleteScopeSheet extends StatelessWidget {
  const _DeleteScopeSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.md,
                  0,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l.planDeleteScopeTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.event_busy_rounded),
                title: Text(l.planDeleteScopeThis),
                onTap: () => Navigator.of(context).pop(_DeleteScope.thisDay),
              ),
              ListTile(
                leading: const Icon(Icons.fast_forward_rounded),
                title: Text(l.planDeleteScopeFollowing),
                onTap: () => Navigator.of(context).pop(_DeleteScope.following),
              ),
              ListTile(
                leading: const Icon(Icons.delete_sweep_rounded),
                title: Text(l.planDeleteSeries),
                onTap: () => Navigator.of(context).pop(_DeleteScope.series),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EntryActionsSheet extends StatelessWidget {
  const _EntryActionsSheet({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.edit_rounded),
                title: Text(l.editPlanEntry),
                onTap: () => Navigator.of(context).pop(_EntryAction.edit),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: Text(l.delete),
                onTap: () => Navigator.of(context).pop(_EntryAction.delete),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Glass header with the day's relative label, full date and a progress ring.
class _PlanHeader extends ConsumerWidget {
  const _PlanHeader({required this.date, required this.entries});

  final DateTime date;
  final List<PlanEntry> entries;

  static const _weekdays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'
  ];
  static const _months = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
    'September', 'October', 'November', 'December'
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final today = DailyPlanScreen._dayOnly(ref.watch(clockProvider)());
    final diff = date.difference(today).inDays;

    final relative = switch (diff) {
      0 => l.agendaToday,
      1 => l.agendaTomorrow,
      -1 => l.planYesterday,
      _ => _weekdays[date.weekday - 1],
    };
    final fullDate = '${date.day} ${_months[date.month - 1]} ${date.year}';

    final done = entries.where((e) => e.done).length;
    final total = entries.length;
    final progress = total == 0 ? 0.0 : done / total;
    // The streak is earned from completing the daily plan (≥90% of the day),
    // so its flame lives here rather than on the task board.
    final streak = ref.watch(effectiveStreakProvider);

    return GlassContainer(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  relative,
                  style: theme.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 2),
                Text(
                  fullDate,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                if (total > 0) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l.planProgressDone(done, total),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          Container(
            margin: const EdgeInsetsDirectional.only(end: AppSpacing.md),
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
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 6,
                    backgroundColor:
                        theme.colorScheme.primary.withValues(alpha: 0.18),
                    valueColor:
                        AlwaysStoppedAnimation(theme.colorScheme.primary),
                  ),
                ),
                Text(
                  '${(progress * 100).round()}%',
                  style: theme.textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
