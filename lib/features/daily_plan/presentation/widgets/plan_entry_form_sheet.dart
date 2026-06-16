import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/glass_pickers.dart';
import '../../domain/entities/plan_entry.dart';
import '../plan_palette.dart';
import '../providers/daily_plan_providers.dart';

/// Opens the glass bottom sheet to create or edit a plan entry on [date].
Future<void> showPlanEntryFormSheet(
  BuildContext context, {
  required DateTime date,
  PlanEntry? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // Keep the sheet below the status bar even when the keyboard makes it tall.
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _PlanEntryFormSheet(date: date, existing: existing),
  );
}

class _PlanEntryFormSheet extends ConsumerStatefulWidget {
  const _PlanEntryFormSheet({required this.date, this.existing});

  final DateTime date;
  final PlanEntry? existing;

  @override
  ConsumerState<_PlanEntryFormSheet> createState() =>
      _PlanEntryFormSheetState();
}

class _PlanEntryFormSheetState extends ConsumerState<_PlanEntryFormSheet> {
  final _title = TextEditingController();
  final _note = TextEditingController();
  late int _startMinute;
  int? _endMinute;
  int _colorIndex = 0;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  /// Earliest minute-of-day that may be scheduled: the current time when the
  /// plan is for today, otherwise 0 (any time on a future day). Keeps the plan
  /// consistent with the clock — you can't schedule something already past.
  int get _minMinute {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(widget.date.year, widget.date.month, widget.date.day);
    if (day.isAfter(today)) return 0;
    return now.hour * 60 + now.minute;
  }

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title;
      _note.text = e.note ?? '';
      _startMinute = e.startMinute;
      _endMinute = e.endMinute;
      _colorIndex = e.colorIndex;
    } else {
      // Default to the next round half-hour, never before the minimum.
      final now = DateTime.now();
      final slot = (((now.hour * 60 + now.minute) + 29) ~/ 30) * 30;
      _startMinute = slot.clamp(_minMinute, 23 * 60 + 59);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickStart() async {
    final picked = await showGlassTimePicker(
      context: context,
      initialTime: minutesToTimeOfDay(_startMinute),
    );
    if (picked == null || !mounted) return;
    final minutes = timeOfDayToMinutes(picked);
    if (minutes < _minMinute) {
      showGlassSnackBar(
        context,
        AppLocalizations.of(context).planTimeInPast,
        kind: GlassSnackKind.error,
      );
      return;
    }
    setState(() {
      _startMinute = minutes;
      // Keep end after start.
      if (_endMinute != null && _endMinute! <= _startMinute) _endMinute = null;
    });
  }

  Future<void> _pickEnd() async {
    final initial = _endMinute ?? (_startMinute + 60).clamp(0, 24 * 60 - 1);
    final picked = await showGlassTimePicker(
      context: context,
      initialTime: minutesToTimeOfDay(initial),
    );
    if (picked == null) return;
    setState(() => _endMinute = timeOfDayToMinutes(picked));
  }

  Future<void> _save() async {
    final title = _title.text.trim();
    final l = AppLocalizations.of(context);
    if (title.isEmpty) {
      showGlassSnackBar(context, l.titleRequired, kind: GlassSnackKind.error);
      return;
    }
    if (_startMinute < _minMinute) {
      showGlassSnackBar(context, l.planTimeInPast, kind: GlassSnackKind.error);
      return;
    }
    if (_endMinute != null && _endMinute! <= _startMinute) {
      showGlassSnackBar(
        context,
        l.planEndBeforeStart,
        kind: GlassSnackKind.error,
      );
      return;
    }

    setState(() => _saving = true);
    final repo = ref.read(dailyPlanRepositoryProvider);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();

    final result = _isEditing
        ? await repo.updateEntry(
            widget.existing!.copyWith(
              startMinute: _startMinute,
              endMinute: () => _endMinute,
              title: title,
              note: () => note,
              colorIndex: _colorIndex,
            ),
          )
        : await repo.addEntry(
            PlanEntryDraft(
              date: widget.date,
              startMinute: _startMinute,
              endMinute: _endMinute,
              title: title,
              note: note,
              colorIndex: _colorIndex,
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
    final accent = PlanPalette.at(_colorIndex);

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
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.4,
                      ),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _isEditing ? l.editPlanEntry : l.addPlanEntry,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _title,
                  autofocus: !_isEditing,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: l.titleLabel,
                    hintText: l.titleHint,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _TimeField(
                        label: l.startTimeLabel,
                        value: formatMinuteOfDay(_startMinute),
                        accent: accent,
                        onTap: _pickStart,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _endMinute == null
                          ? OutlinedButton.icon(
                              onPressed: _pickEnd,
                              icon: const Icon(Icons.add_rounded, size: 18),
                              label: Text(l.setEndTime),
                            )
                          : _TimeField(
                              label: l.endTimeLabel,
                              value: formatMinuteOfDay(_endMinute!),
                              accent: accent,
                              onTap: _pickEnd,
                              onClear: () => setState(() => _endMinute = null),
                            ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(l.colorLabel, style: theme.textTheme.titleSmall),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: [
                    for (var i = 0; i < PlanPalette.colors.length; i++)
                      GestureDetector(
                        onTap: () => setState(() => _colorIndex = i),
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: PlanPalette.colors[i],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: i == _colorIndex
                                  ? theme.colorScheme.onSurface
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                          child: i == _colorIndex
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 18,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _note,
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: l.planNoteLabel),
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

class _TimeField extends StatelessWidget {
  const _TimeField({
    required this.label,
    required this.value,
    required this.accent,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final String value;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
          border: Border.all(color: accent.withValues(alpha: 0.5), width: 1.4),
          color: accent.withValues(alpha: 0.08),
        ),
        child: Row(
          children: [
            Icon(Icons.schedule_rounded, size: 18, color: accent),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: theme.textTheme.labelSmall),
                Text(
                  value,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const Spacer(),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(
                  Icons.clear_rounded,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
