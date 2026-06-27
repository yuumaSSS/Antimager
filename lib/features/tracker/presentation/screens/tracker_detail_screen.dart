import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/tracker.dart';
import '../../domain/entities/tracker_entry.dart';
import '../providers/tracker_providers.dart';
import '../tracker_category_ui.dart';
import '../tracker_format.dart';
import '../widgets/log_progress_sheet.dart';
import '../widgets/tracker_form_sheet.dart';

/// One tracker's progress, controls to log more, and the full entry history.
class TrackerDetailScreen extends ConsumerWidget {
  const TrackerDetailScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final trackerAsync = ref.watch(trackerProvider(id));

    return Scaffold(
      appBar: glassAppBar(
        title: Text(l.trackerDetailTitle),
        actions: [
          AsyncValueView<Tracker?>(
            value: trackerAsync,
            data: (tracker) {
              if (tracker == null) return const SizedBox.shrink();
              return Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_rounded),
                    tooltip: l.edit,
                    onPressed: () =>
                        showTrackerFormSheet(context, existing: tracker),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded),
                    tooltip: l.delete,
                    onPressed: () => _delete(context, ref, tracker),
                  ),
                ],
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: AsyncValueView<Tracker?>(
          value: trackerAsync,
          data: (tracker) {
            if (tracker == null) {
              return EmptyState(
                icon: Icons.track_changes_rounded,
                title: l.trackerNotFoundTitle,
                message: l.trackerNotFoundMessage,
              );
            }
            return _Body(tracker: tracker);
          },
        ),
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    Tracker tracker,
  ) async {
    final l = AppLocalizations.of(context);
    final ok = await showConfirmDialog(
      context,
      title: l.deleteTrackerTitle,
      message: l.deleteTrackerMessage(tracker.title),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    final result =
        await ref.read(trackerRepositoryProvider).deleteTracker(tracker.id);
    if (!context.mounted) return;
    result.fold(
      (f) => showGlassSnackBar(context, f.message, kind: GlassSnackKind.error),
      (_) => Navigator.of(context).pop(),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.tracker});

  final Tracker tracker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final entriesAsync = ref.watch(trackerEntriesProvider(tracker.id));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: _ProgressHeader(tracker: tracker),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: DepthButton(
            label: l.trackerLogProgress,
            icon: Icons.add_rounded,
            color: tracker.category.color,
            onPressed: () => showLogProgressSheet(context, tracker: tracker),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Expanded(
          child: AsyncValueView<List<TrackerEntry>>(
            value: entriesAsync,
            data: (entries) {
              if (entries.isEmpty) {
                return EmptyState(
                  icon: Icons.timeline_rounded,
                  title: l.trackerNoEntriesTitle,
                  message: l.trackerNoEntriesMessage,
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  0,
                  AppSpacing.lg,
                  96,
                ),
                itemCount: entries.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        l.trackerHistory,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    );
                  }
                  final entry = entries[i - 1];
                  return _EntryTile(
                    entry: entry,
                    unit: tracker.unit,
                    accent: tracker.category.color,
                    onDelete: () => ref
                        .read(trackerRepositoryProvider)
                        .deleteEntry(entry.id),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.tracker});

  final Tracker tracker;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final accent = tracker.category.color;
    final progress = tracker.progress;
    final unit = tracker.unit == null ? '' : ' ${tracker.unit}';

    return GlassContainer(
      tint: accent,
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 76,
                  height: 76,
                  child: CircularProgressIndicator(
                    value: progress ?? 0,
                    strokeWidth: 8,
                    backgroundColor: accent.withValues(alpha: 0.15),
                    valueColor: AlwaysStoppedAnimation(accent),
                  ),
                ),
                Icon(tracker.category.icon, color: accent),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tracker.title,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  tracker.hasTarget
                      ? l.trackerProgressOf(
                          formatTrackerAmount(tracker.current),
                          '${formatTrackerAmount(tracker.target!)}$unit',
                        )
                      : '${formatTrackerAmount(tracker.current)}$unit',
                  style: theme.textTheme.titleMedium?.copyWith(color: accent),
                ),
                if (tracker.hasTarget && !tracker.isComplete)
                  Text(
                    l.trackerRemaining(
                      '${formatTrackerAmount(tracker.remaining)}$unit',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                if (tracker.isComplete)
                  Text(
                    l.trackerComplete,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                if (tracker.note != null && tracker.note!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(tracker.note!, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.unit,
    required this.accent,
    required this.onDelete,
  });

  final TrackerEntry entry;
  final String? unit;
  final Color accent;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final positive = entry.amount >= 0;
    final sign = positive ? '+' : '−';
    final unitText = unit == null ? '' : ' $unit';

    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        decoration: BoxDecoration(
          color: theme.colorScheme.error.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        ),
        child: Row(
          children: [
            Text(
              '$sign${formatTrackerAmount(entry.amount.abs())}$unitText',
              style: theme.textTheme.titleMedium?.copyWith(
                color: positive ? accent : theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entry.note != null && entry.note!.isNotEmpty)
                    Text(entry.note!, style: theme.textTheme.bodyMedium),
                  Text(
                    _formatDate(entry.loggedAt),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime d) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year}-${two(d.month)}-${two(d.day)} ${two(d.hour)}:${two(d.minute)}';
  }
}
