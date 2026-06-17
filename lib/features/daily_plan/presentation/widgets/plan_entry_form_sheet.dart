import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/glass_pickers.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/entities/plan_recurrence.dart';
import '../../domain/entities/plan_template.dart';
import '../plan_palette.dart';
import '../providers/daily_plan_providers.dart';

/// Repeat options surfaced in the form. `none` is a one-off entry; the rest map
/// to a `PlanRecurrence` for a recurring template.
enum _RepeatMode { none, daily, weekly, everyNDays }

/// Scope of an edit on a recurring occurrence.
enum _EditScope { thisDay, all }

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

  // Recurrence state.
  _RepeatMode _repeat = _RepeatMode.none;
  final Set<int> _weekdays = {}; // 1..7 (Mon..Sun)
  int _interval = 2;
  DateTime? _endDate;

  /// The series this entry belongs to (loaded when editing a recurring
  /// occurrence), so "all events" edits can target the template.
  PlanTemplate? _template;

  bool get _isEditing => widget.existing != null;

  bool get _isRecurringEntry => widget.existing?.isRecurring ?? false;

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
    // Default weekly selection to the viewed day's weekday.
    _weekdays.add(widget.date.weekday);
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title;
      _note.text = e.note ?? '';
      _startMinute = e.startMinute;
      _endMinute = e.endMinute;
      _colorIndex = e.colorIndex;
      if (e.isRecurring) _loadTemplate(e.templateId!);
    } else {
      // Default to the next round half-hour, never before the minimum.
      final now = DateTime.now();
      final slot = (((now.hour * 60 + now.minute) + 29) ~/ 30) * 30;
      _startMinute = slot.clamp(_minMinute, 23 * 60 + 59);
    }
  }

  /// Loads the series definition for a recurring occurrence so the repeat
  /// controls reflect (and can edit) the whole series.
  Future<void> _loadTemplate(String templateId) async {
    final result =
        await ref.read(dailyPlanRepositoryProvider).getTemplate(templateId);
    if (!mounted) return;
    final template = result.valueOrNull;
    if (template == null) return;
    setState(() {
      _template = template;
      _repeat = switch (template.recurrence) {
        PlanRecurrence.daily => _RepeatMode.daily,
        PlanRecurrence.weekly => _RepeatMode.weekly,
        PlanRecurrence.everyNDays => _RepeatMode.everyNDays,
      };
      _interval = template.intervalDays;
      _endDate = template.endDate;
      if (template.recurrence == PlanRecurrence.weekly) {
        _weekdays
          ..clear()
          ..addAll(_weekdaysFromMask(template.weekdayMask));
      }
    });
  }

  static Set<int> _weekdaysFromMask(int mask) => {
        for (var i = 0; i < 7; i++)
          if (mask & (1 << i) != 0) i + 1,
      };

  int get _weekdayMask {
    var mask = 0;
    for (final wd in _weekdays) {
      mask |= 1 << (wd - 1);
    }
    return mask;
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
    if (_repeat == _RepeatMode.weekly && _weekdays.isEmpty) {
      showGlassSnackBar(
        context,
        l.planRepeatPickWeekday,
        kind: GlassSnackKind.error,
      );
      return;
    }

    // Editing a recurring occurrence: ask whether to apply to this day or all.
    if (_isRecurringEntry) {
      final scope = await _askEditScope();
      if (scope == null || !mounted) return;
      if (scope == _EditScope.all) {
        // Make sure the series is loaded so we update it (not create a new one).
        if (_template == null) await _loadTemplate(widget.existing!.templateId!);
        if (!mounted) return;
        await _saveSeries(title);
        return;
      }
      // "This day only" falls through to a plain single-row update below.
    }

    final note = _note.text.trim().isEmpty ? null : _note.text.trim();

    // A new (or one-off) entry set to repeat creates a series instead.
    if (!_isRecurringEntry && _repeat != _RepeatMode.none) {
      await _saveSeries(title, replacingEntryId: widget.existing?.id);
      return;
    }

    setState(() => _saving = true);
    final save = ref.read(savePlanEntryProvider);
    final result = _isEditing
        ? await save.update(
            widget.existing!.copyWith(
              startMinute: _startMinute,
              endMinute: () => _endMinute,
              title: title,
              note: () => note,
              colorIndex: _colorIndex,
            ),
          )
        : await save.create(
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

  PlanRecurrence get _recurrence => switch (_repeat) {
        _RepeatMode.weekly => PlanRecurrence.weekly,
        _RepeatMode.everyNDays => PlanRecurrence.everyNDays,
        _ => PlanRecurrence.daily,
      };

  /// Creates or updates the recurring series behind this entry. When
  /// [replacingEntryId] is given (a one-off being turned into a habit), that
  /// original single row is removed after the series is created.
  Future<void> _saveSeries(String title, {String? replacingEntryId}) async {
    setState(() => _saving = true);
    final note = _note.text.trim().isEmpty ? null : _note.text.trim();
    final save = ref.read(savePlanTemplateProvider);
    final existingTemplate = _template;

    final result = existingTemplate != null
        ? await save.update(
            existingTemplate.copyWith(
              startMinute: _startMinute,
              endMinute: () => _endMinute,
              title: title,
              note: () => note,
              colorIndex: _colorIndex,
              recurrence: _recurrence,
              intervalDays: _interval,
              weekdayMask: _weekdayMask,
              endDate: () => _endDate,
            ),
          )
        : await save.create(
            PlanTemplateDraft(
              startMinute: _startMinute,
              endMinute: _endMinute,
              title: title,
              note: note,
              colorIndex: _colorIndex,
              recurrence: _recurrence,
              intervalDays: _interval,
              weekdayMask: _weekdayMask,
              startDate: widget.date,
              endDate: _endDate,
            ),
          );

    if (result is! FailureResult && replacingEntryId != null) {
      await ref.read(deletePlanEntryProvider).call(replacingEntryId);
    }

    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (f) => showGlassSnackBar(context, f.message, kind: GlassSnackKind.error),
      (_) => Navigator.of(context).pop(),
    );
  }

  Future<_EditScope?> _askEditScope() {
    final l = AppLocalizations.of(context);
    return showModalBottomSheet<_EditScope>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.today_rounded),
                  title: Text(l.planEditScopeThis),
                  onTap: () => Navigator.of(context).pop(_EditScope.thisDay),
                ),
                ListTile(
                  leading: const Icon(Icons.repeat_rounded),
                  title: Text(l.planEditScopeAll),
                  onTap: () => Navigator.of(context).pop(_EditScope.all),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickEndDate() async {
    final picked = await showGlassDatePicker(
      context: context,
      initialDate: _endDate ?? widget.date.add(const Duration(days: 30)),
      firstDate: widget.date,
      lastDate: DateTime(widget.date.year + 3),
    );
    if (picked == null) return;
    setState(() => _endDate = DateTime(picked.year, picked.month, picked.day));
  }

  /// The "Repeat" block: a frequency chooser plus the controls each mode needs
  /// (weekday chips for weekly, an interval stepper for every-N-days) and an
  /// optional end date. Turns a one-off entry into a recurring habit.
  Widget _buildRepeatSection(
    ThemeData theme,
    AppLocalizations l,
    Color accent,
  ) {
    final weekdayLabels = [
      l.planWeekdayMon,
      l.planWeekdayTue,
      l.planWeekdayWed,
      l.planWeekdayThu,
      l.planWeekdayFri,
      l.planWeekdaySat,
      l.planWeekdaySun,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.repeat_rounded, size: 18, color: accent),
            const SizedBox(width: AppSpacing.sm),
            Text(l.planRepeatLabel, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            for (final mode in _RepeatMode.values)
              ChoiceChip(
                label: Text(_repeatLabel(l, mode)),
                selected: _repeat == mode,
                onSelected: (_) => setState(() => _repeat = mode),
              ),
          ],
        ),
        if (_repeat == _RepeatMode.weekly) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var wd = 1; wd <= 7; wd++)
                FilterChip(
                  label: Text(weekdayLabels[wd - 1]),
                  selected: _weekdays.contains(wd),
                  onSelected: (sel) => setState(() {
                    sel ? _weekdays.add(wd) : _weekdays.remove(wd);
                  }),
                ),
            ],
          ),
        ],
        if (_repeat == _RepeatMode.everyNDays) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Text(l.planRepeatEveryNDaysValue(_interval)),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline_rounded),
                onPressed: _interval > 1
                    ? () => setState(() => _interval--)
                    : null,
              ),
              Text('$_interval',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded),
                onPressed: _interval < 30
                    ? () => setState(() => _interval++)
                    : null,
              ),
            ],
          ),
        ],
        if (_repeat != _RepeatMode.none) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.event_available_rounded, size: 18, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  _endDate == null
                      ? l.planRepeatNoEnd
                      : l.planRepeatEndsOn(_formatDate(_endDate!)),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              if (_endDate != null)
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () => setState(() => _endDate = null),
                ),
              TextButton(
                onPressed: _pickEndDate,
                child: Text(l.planRepeatSetEnd),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String _repeatLabel(AppLocalizations l, _RepeatMode mode) => switch (mode) {
        _RepeatMode.none => l.planRepeatNone,
        _RepeatMode.daily => l.planRepeatDaily,
        _RepeatMode.weekly => l.planRepeatWeekly,
        _RepeatMode.everyNDays => l.planRepeatEveryNDays,
      };

  static String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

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
                const SizedBox(height: AppSpacing.lg),
                _buildRepeatSection(theme, l, accent),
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
