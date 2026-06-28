import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/celebration.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/tracker.dart';
import '../../domain/entities/tracker_item.dart';
import '../providers/tracker_providers.dart';
import '../tracker_category_ui.dart';
import '../widgets/tracker_form_sheet.dart';

/// One tracker's progress ring and its checklist of milestone items.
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
    final itemsAsync = ref.watch(trackerItemsProvider(tracker.id));

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        96,
      ),
      children: [
        _ProgressHeader(tracker: tracker),
        const SizedBox(height: AppSpacing.lg),
        AsyncValueView<List<TrackerItem>>(
          value: itemsAsync,
          data: (items) => _Checklist(tracker: tracker, items: items),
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
                  l.trackerProgressOf('${tracker.doneCount}', '${tracker.totalCount}'),
                  style: theme.textTheme.titleMedium?.copyWith(color: accent),
                ),
                if (tracker.isComplete)
                  Text(
                    l.trackerComplete,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else if (tracker.hasItems)
                  Text(
                    l.trackerRemaining('${tracker.remaining}'),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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

/// The editable checklist: tick items off, add new ones, remove them. Firing a
/// celebration the moment the last item is ticked (mirrors task completion).
class _Checklist extends ConsumerStatefulWidget {
  const _Checklist({required this.tracker, required this.items});

  final Tracker tracker;
  final List<TrackerItem> items;

  @override
  ConsumerState<_Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends ConsumerState<_Checklist> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    await ref.read(trackerRepositoryProvider).addItem(widget.tracker.id, text);
  }

  Future<void> _toggle(TrackerItem item, bool done) async {
    await ref.read(trackerRepositoryProvider).setItemDone(item.id, done);
    final willComplete =
        done && widget.tracker.doneCount + 1 >= widget.tracker.totalCount;
    if (done && willComplete && widget.tracker.totalCount > 0) {
      ref.read(celebrationProvider.notifier).celebrate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final accent = widget.tracker.category.color;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(l.trackerItemsLabel, style: theme.textTheme.titleMedium),
            const Spacer(),
            if (widget.items.isNotEmpty)
              Text(
                l.trackerProgressOf(
                  '${widget.tracker.doneCount}',
                  '${widget.tracker.totalCount}',
                ),
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (widget.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              l.trackerNoItemsMessage,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final item in widget.items)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Row(
              children: [
                Checkbox(
                  value: item.done,
                  activeColor: accent,
                  onChanged: (v) => _toggle(item, v ?? false),
                ),
                Expanded(
                  child: Text(
                    item.title,
                    style: item.done
                        ? theme.textTheme.bodyLarge?.copyWith(
                            decoration: TextDecoration.lineThrough,
                            color: theme.colorScheme.onSurfaceVariant,
                          )
                        : theme.textTheme.bodyLarge,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  tooltip: l.trackerRemoveItem,
                  onPressed: () =>
                      ref.read(trackerRepositoryProvider).deleteItem(item.id),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.trackerItemHint),
                onSubmitted: (_) => _add(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filledTonal(
              icon: const Icon(Icons.add_rounded),
              tooltip: l.trackerAddItem,
              onPressed: _add,
            ),
          ],
        ),
      ],
    );
  }
}
