import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../../shared/widgets/glass_pickers.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/entities/plan_location.dart';
import '../../domain/entities/plan_series.dart';
import '../../domain/entities/recurrence_rule.dart';
import '../plan_palette.dart';
import '../providers/daily_plan_providers.dart';
import '../screens/location_picker_screen.dart';

/// Repeat options offered on the form. `none` is a one-off entry; the rest map
/// to a [PlanFrequency] for a recurring [PlanSeries].
enum _Repeat { none, daily, weekly, monthly }

/// Scope of an edit applied to a recurring occurrence.
enum _EditScope { thisDay, following, all }

/// Opens the glass bottom sheet to create or edit a plan entry on [date].
Future<void> showPlanEntryFormSheet(
  BuildContext context, {
  required DateTime date,
  PlanEntry? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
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
  final _link = TextEditingController();
  late int _startMinute;
  int? _endMinute;
  int _colorIndex = 0;
  PlanLocation? _location;
  bool _saving = false;

  late _Repeat _repeat;
  int _interval = 1;
  final Set<int> _weekdays = {}; // 1..7 (Mon..Sun)
  DateTime? _endDate;

  /// The series an edited recurring occurrence belongs to (loaded async), so
  /// "all"/"following" edits can target it.
  PlanSeries? _series;

  bool get _isEditing => widget.existing != null;

  bool get _isRecurringEntry => widget.existing?.isRecurring ?? false;

  /// Earliest minute-of-day that may be scheduled: the current time when the
  /// plan is for today, otherwise 0.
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
    _weekdays.add(widget.date.weekday);
    final e = widget.existing;
    if (e != null) {
      _title.text = e.title;
      _note.text = e.note ?? '';
      _link.text = e.link ?? '';
      _startMinute = e.startMinute;
      _endMinute = e.endMinute;
      _colorIndex = e.colorIndex;
      _location = e.location;
      _repeat = e.isRecurring ? _Repeat.daily : _Repeat.none;
      if (e.isRecurring && e.seriesId != null) _loadSeries(e.seriesId!);
    } else {
      _repeat = _Repeat.none;
      final now = DateTime.now();
      final slot = (((now.hour * 60 + now.minute) + 29) ~/ 30) * 30;
      _startMinute = slot.clamp(_minMinute, 23 * 60 + 59);
    }
  }

  /// Loads the series for an edited recurring occurrence so the repeat controls
  /// reflect (and can edit) the whole series.
  Future<void> _loadSeries(String seriesId) async {
    final result =
        await ref.read(dailyPlanRepositoryProvider).getSeries(seriesId);
    final series = result.valueOrNull;
    if (!mounted || series == null) return;
    setState(() {
      _series = series;
      _repeat = switch (series.rule.frequency) {
        PlanFrequency.daily => _Repeat.daily,
        PlanFrequency.weekly => _Repeat.weekly,
        PlanFrequency.monthly => _Repeat.monthly,
      };
      _interval = series.rule.interval;
      _endDate = series.rule.until;
      if (series.rule.frequency == PlanFrequency.weekly) {
        _weekdays
          ..clear()
          ..addAll(series.rule.weekdays);
      }
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _note.dispose();
    _link.dispose();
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

  /// Builds the recurrence rule from the current controls, anchored at [start].
  RecurrenceRule _buildRule(DateTime start) {
    return switch (_repeat) {
      _Repeat.weekly => RecurrenceRule(
          frequency: PlanFrequency.weekly,
          interval: _interval,
          weekdayMask: RecurrenceRule.maskFromWeekdays(_weekdays),
          startDate: start,
          until: _endDate,
        ),
      _Repeat.monthly => RecurrenceRule(
          frequency: PlanFrequency.monthly,
          interval: _interval,
          startDate: start,
          until: _endDate,
        ),
      _ => RecurrenceRule(
          frequency: PlanFrequency.daily,
          interval: _interval,
          startDate: start,
          until: _endDate,
        ),
    };
  }

  Future<void> _save() async {
    // Drop the keyboard first so the sheet can animate cleanly back down.
    FocusScope.of(context).unfocus();
    final l = AppLocalizations.of(context);
    final title = _title.text.trim();
    if (title.isEmpty) {
      showGlassSnackBar(context, l.titleRequired, kind: GlassSnackKind.error);
      return;
    }
    // Only newly chosen times must be in the future — keeping an existing
    // entry's (possibly already-passed) start time must stay editable, or a
    // block could never be retouched (note, link…) after it started.
    final timeChanged =
        widget.existing == null || _startMinute != widget.existing!.startMinute;
    if (timeChanged && _startMinute < _minMinute) {
      showGlassSnackBar(context, l.planTimeInPast, kind: GlassSnackKind.error);
      return;
    }
    if (_endMinute != null && _endMinute! <= _startMinute) {
      showGlassSnackBar(context, l.planEndBeforeStart,
          kind: GlassSnackKind.error);
      return;
    }
    if (_repeat == _Repeat.weekly && _weekdays.isEmpty) {
      showGlassSnackBar(context, l.planRepeatPickWeekday,
          kind: GlassSnackKind.error);
      return;
    }

    try {
      // Editing an occurrence of a recurring series: ask the scope.
      if (_isRecurringEntry) {
        if (_series == null) await _loadSeries(widget.existing!.seriesId!);
        if (!mounted) return;
        if (_series == null) {
          showGlassSnackBar(context, l.somethingWrong,
              kind: GlassSnackKind.error);
          return;
        }
        final scope = await _askEditScope();
        if (scope == null || !mounted) return;
        switch (scope) {
          case _EditScope.thisDay:
            await _saveThisDay(title);
          case _EditScope.following:
            await _saveFollowing(title);
          case _EditScope.all:
            await _saveAll(title);
        }
        return;
      }

      // New or one-off: a chosen repeat creates a series; otherwise a one-off.
      if (_repeat == _Repeat.none) {
        await _saveOneOff(title);
      } else {
        await _saveNewSeries(title, replacingEntryId: widget.existing?.id);
      }
    } catch (_) {
      // Never leave the button stuck disabled / the sheet stuck open on a
      // thrown error — reset and surface it.
      if (!mounted) return;
      setState(() => _saving = false);
      showGlassSnackBar(context, l.somethingWrong, kind: GlassSnackKind.error);
    }
  }

  String? get _noteOrNull =>
      _note.text.trim().isEmpty ? null : _note.text.trim();

  String? get _linkOrNull =>
      _link.text.trim().isEmpty ? null : _link.text.trim();

  Future<void> _saveOneOff(String title) async {
    setState(() => _saving = true);
    final save = ref.read(savePlanEntryProvider);
    final result = _isEditing
        ? await save.update(
            widget.existing!.copyWith(
              startMinute: _startMinute,
              endMinute: () => _endMinute,
              title: title,
              note: () => _noteOrNull,
              colorIndex: _colorIndex,
              location: () => _location,
              link: () => _linkOrNull,
            ),
          )
        : await save.create(
            PlanEntryDraft(
              date: widget.date,
              startMinute: _startMinute,
              endMinute: _endMinute,
              title: title,
              note: _noteOrNull,
              colorIndex: _colorIndex,
              location: _location,
              link: _linkOrNull,
            ),
          );
    _finish(result);
  }

  Future<void> _saveThisDay(String title) async {
    setState(() => _saving = true);
    final result = await ref.read(savePlanEntryProvider).update(
          widget.existing!.copyWith(
            startMinute: _startMinute,
            endMinute: () => _endMinute,
            title: title,
            note: () => _noteOrNull,
            colorIndex: _colorIndex,
            location: () => _location,
            link: () => _linkOrNull,
          ),
        );
    _finish(result);
  }

  Future<void> _saveAll(String title) async {
    setState(() => _saving = true);
    final series = _series!;
    final result = await ref.read(savePlanSeriesProvider).update(
          series.copyWith(
            startMinute: _startMinute,
            endMinute: () => _endMinute,
            title: title,
            note: () => _noteOrNull,
            colorIndex: _colorIndex,
            location: () => _location,
            link: () => _linkOrNull,
            // Keep the original start anchor; only the schedule shape changes.
            rule: _buildRule(series.rule.startDate),
          ),
        );
    _finish(result);
  }

  Future<void> _saveFollowing(String title) async {
    setState(() => _saving = true);
    final from = widget.existing!.occurrenceDate ?? widget.date;
    final result = await ref.read(savePlanSeriesProvider).splitFrom(
          original: _series!,
          fromDate: from,
          newPart: PlanSeriesDraft(
            startMinute: _startMinute,
            endMinute: _endMinute,
            title: title,
            note: _noteOrNull,
            colorIndex: _colorIndex,
            location: _location,
            link: _linkOrNull,
            rule: _buildRule(from),
          ),
        );
    _finish(result);
  }

  Future<void> _saveNewSeries(String title, {String? replacingEntryId}) async {
    setState(() => _saving = true);
    final result = await ref.read(savePlanSeriesProvider).create(
          PlanSeriesDraft(
            startMinute: _startMinute,
            endMinute: _endMinute,
            title: title,
            note: _noteOrNull,
            colorIndex: _colorIndex,
            location: _location,
            link: _linkOrNull,
            rule: _buildRule(widget.date),
          ),
        );
    if (result is! FailureResult && replacingEntryId != null) {
      await ref.read(deletePlanEntryProvider).call(replacingEntryId);
    }
    _finish(result);
  }

  void _finish(Result result) {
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(l.planEditScopeTitle,
                        style: Theme.of(context).textTheme.titleSmall),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.today_rounded),
                  title: Text(l.planEditScopeThis),
                  onTap: () => Navigator.of(context).pop(_EditScope.thisDay),
                ),
                ListTile(
                  leading: const Icon(Icons.fast_forward_rounded),
                  title: Text(l.planEditScopeFollowing),
                  onTap: () => Navigator.of(context).pop(_EditScope.following),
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

  Future<void> _pickLocation() async {
    FocusScope.of(context).unfocus();
    final picked = await Navigator.of(context).push<PlanLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initial: _location),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() => _location = picked);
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
                      color: theme.colorScheme.onSurfaceVariant
                          .withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _isEditing ? l.editPlanEntry : l.addPlanEntry,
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
                              ? const Icon(Icons.check_rounded,
                                  size: 18, color: Colors.white)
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
                TextField(
                  controller: _link,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: l.planLinkLabel,
                    hintText: l.planLinkHint,
                    prefixIcon: const Icon(Icons.link_rounded, size: 20),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _LocationSection(
                  location: _location,
                  accent: accent,
                  onPick: _pickLocation,
                  onClear: () => setState(() => _location = null),
                ),
                const SizedBox(height: AppSpacing.lg),
                _RepeatSection(
                  repeat: _repeat,
                  interval: _interval,
                  weekdays: _weekdays,
                  endDate: _endDate,
                  accent: accent,
                  allowNone: !_isRecurringEntry,
                  onRepeatChanged: (r) => setState(() => _repeat = r),
                  onIntervalChanged: (v) => setState(() => _interval = v),
                  onWeekdayToggled: (wd, sel) => setState(() {
                    sel ? _weekdays.add(wd) : _weekdays.remove(wd);
                  }),
                  onPickEnd: _pickEndDate,
                  onClearEnd: () => setState(() => _endDate = null),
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

/// The "Repeat" block: a frequency chooser plus the controls each mode needs
/// (an interval stepper, weekday chips for weekly) and an optional end date.
class _RepeatSection extends StatelessWidget {
  const _RepeatSection({
    required this.repeat,
    required this.interval,
    required this.weekdays,
    required this.endDate,
    required this.accent,
    required this.allowNone,
    required this.onRepeatChanged,
    required this.onIntervalChanged,
    required this.onWeekdayToggled,
    required this.onPickEnd,
    required this.onClearEnd,
  });

  final _Repeat repeat;
  final int interval;
  final Set<int> weekdays;
  final DateTime? endDate;
  final Color accent;
  final bool allowNone;
  final ValueChanged<_Repeat> onRepeatChanged;
  final ValueChanged<int> onIntervalChanged;
  final void Function(int weekday, bool selected) onWeekdayToggled;
  final VoidCallback onPickEnd;
  final VoidCallback onClearEnd;

  static String _label(AppLocalizations l, _Repeat mode) => switch (mode) {
        _Repeat.none => l.planRepeatNone,
        _Repeat.daily => l.planRepeatDaily,
        _Repeat.weekly => l.planRepeatWeekly,
        _Repeat.monthly => l.planRepeatMonthly,
      };

  static String _intervalLabel(AppLocalizations l, _Repeat mode, int n) =>
      switch (mode) {
        _Repeat.weekly => l.planRepeatEveryWeeks(n),
        _Repeat.monthly => l.planRepeatEveryMonths(n),
        _ => l.planRepeatEveryDays(n),
      };

  static String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final modes = [
      if (allowNone) _Repeat.none,
      _Repeat.daily,
      _Repeat.weekly,
      _Repeat.monthly,
    ];
    final weekdayLabels = [
      l.planWeekdayMon,
      l.planWeekdayTue,
      l.planWeekdayWed,
      l.planWeekdayThu,
      l.planWeekdayFri,
      l.planWeekdaySat,
      l.planWeekdaySun,
    ];
    final repeating = repeat != _Repeat.none;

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
            for (final mode in modes)
              ChoiceChip(
                label: Text(_label(l, mode)),
                selected: repeat == mode,
                onSelected: (_) => onRepeatChanged(mode),
              ),
          ],
        ),
        if (repeating) ...[
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(_intervalLabel(l, repeat, interval)),
              ),
              IconButton(
                icon: const Icon(Icons.remove_circle_outline_rounded),
                onPressed:
                    interval > 1 ? () => onIntervalChanged(interval - 1) : null,
              ),
              Text('$interval',
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              IconButton(
                icon: const Icon(Icons.add_circle_outline_rounded),
                onPressed: interval < 30
                    ? () => onIntervalChanged(interval + 1)
                    : null,
              ),
            ],
          ),
        ],
        if (repeat == _Repeat.weekly) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (var wd = 1; wd <= 7; wd++)
                FilterChip(
                  label: Text(weekdayLabels[wd - 1]),
                  selected: weekdays.contains(wd),
                  onSelected: (sel) => onWeekdayToggled(wd, sel),
                ),
            ],
          ),
        ],
        if (repeating) ...[
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Icon(Icons.event_available_rounded, size: 18, color: accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  endDate == null
                      ? l.planRepeatNoEnd
                      : l.planRepeatEndsOn(_fmtDate(endDate!)),
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              if (endDate != null)
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: onClearEnd,
                ),
              TextButton(onPressed: onPickEnd, child: Text(l.planRepeatSetEnd)),
            ],
          ),
        ],
      ],
    );
  }
}

/// The "Location" block: a header plus either an "add location" button or a
/// chip showing the chosen place (tap to change, clear to remove).
class _LocationSection extends StatelessWidget {
  const _LocationSection({
    required this.location,
    required this.accent,
    required this.onPick,
    required this.onClear,
  });

  final PlanLocation? location;
  final Color accent;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final loc = location;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.place_rounded, size: 18, color: accent),
            const SizedBox(width: AppSpacing.sm),
            Text(l.planLocationLabel, style: theme.textTheme.titleSmall),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (loc == null)
          OutlinedButton.icon(
            onPressed: onPick,
            icon: const Icon(Icons.add_location_alt_rounded, size: 18),
            label: Text(l.planLocationAdd),
          )
        else
          InkWell(
            onTap: onPick,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                border:
                    Border.all(color: accent.withValues(alpha: 0.5), width: 1.4),
                color: accent.withValues(alpha: 0.08),
              ),
              child: Row(
                children: [
                  Icon(Icons.place_rounded, size: 18, color: accent),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          loc.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (loc.name != null && loc.name!.trim().isNotEmpty)
                          Text(
                            loc.coordinates,
                            style: theme.textTheme.labelSmall,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: l.planLocationClear,
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: onClear,
                  ),
                ],
              ),
            ),
          ),
      ],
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
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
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
