import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/entities/tracker.dart';
import '../../domain/entities/tracker_category.dart';
import '../providers/tracker_providers.dart';
import '../tracker_category_ui.dart';

/// Opens the glass bottom sheet to create a tracker, or edit [existing].
Future<void> showTrackerFormSheet(
  BuildContext context, {
  Tracker? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _TrackerFormSheet(existing: existing),
  );
}

class _TrackerFormSheet extends ConsumerStatefulWidget {
  const _TrackerFormSheet({this.existing});

  final Tracker? existing;

  @override
  ConsumerState<_TrackerFormSheet> createState() => _TrackerFormSheetState();
}

class _TrackerFormSheetState extends ConsumerState<_TrackerFormSheet> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  final _item = TextEditingController();
  final List<String> _items = [];
  late TrackerCategory _category;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final t = widget.existing;
    _category = t?.category ?? TrackerCategory.study;
    if (t != null) {
      _title.text = t.title;
      _note.text = t.note ?? '';
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _item.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _item.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _items.add(text);
      _item.clear();
    });
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      showGlassSnackBar(context, l.titleRequired, kind: GlassSnackKind.error);
      return;
    }
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();

    setState(() => _saving = true);
    final repo = ref.read(trackerRepositoryProvider);
    final result = _isEditing
        ? await repo.updateTracker(
            widget.existing!.copyWith(
              title: title,
              note: () => note,
              category: _category,
            ),
          )
        : await repo.createTracker(
            TrackerDraft(
              title: title,
              note: note,
              category: _category,
              itemTitles: _items,
            ),
          );

    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => showGlassSnackBar(context, f.message, kind: GlassSnackKind.error),
      (_) => Navigator.of(context).pop(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final accent = _category.color;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
      ),
      child: SafeArea(
        top: false,
        child: GlassContainer(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _isEditing ? l.editTracker : l.newTracker,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _title,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l.titleLabel,
                    hintText: l.trackerTitleHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l.trackerCategoryLabel, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final c in TrackerCategory.values)
                      ChoiceChip(
                        selected: _category == c,
                        avatar: Icon(
                          c.icon,
                          size: 18,
                          color: _category == c ? Colors.white : c.color,
                        ),
                        label: Text(c.label(l)),
                        selectedColor: c.color,
                        labelStyle: TextStyle(
                          color: _category == c
                              ? Colors.white
                              : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _category = c),
                      ),
                  ],
                ),
                if (!_isEditing) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(l.trackerItemsLabel, style: theme.textTheme.titleSmall),
                  const SizedBox(height: AppSpacing.sm),
                  for (var i = 0; i < _items.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_box_outline_blank_rounded,
                            size: 20,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(_items[i],
                                style: theme.textTheme.bodyLarge),
                          ),
                          IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            tooltip: l.trackerRemoveItem,
                            onPressed: () => setState(() => _items.removeAt(i)),
                          ),
                        ],
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _item,
                          textCapitalization: TextCapitalization.sentences,
                          decoration:
                              InputDecoration(hintText: l.trackerItemHint),
                          onSubmitted: (_) => _addItem(),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      IconButton.filledTonal(
                        icon: const Icon(Icons.add_rounded),
                        tooltip: l.trackerAddItem,
                        onPressed: _addItem,
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _note,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l.trackerNoteLabel),
                ),
                const SizedBox(height: AppSpacing.xl),
                DepthButton(
                  label: l.save,
                  color: accent,
                  onPressed: _saving ? null : _save,
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
