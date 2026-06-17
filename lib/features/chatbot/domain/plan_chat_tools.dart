import '../../daily_plan/domain/entities/plan_entry.dart';
import '../../daily_plan/domain/entities/plan_recurrence.dart';
import '../../daily_plan/domain/entities/plan_template.dart';
import '../../daily_plan/domain/repositories/daily_plan_repository.dart';
import '../../daily_plan/domain/usecases/delete_plan_entry.dart';
import '../../daily_plan/domain/usecases/delete_plan_template.dart';
import '../../daily_plan/domain/usecases/save_plan_entry.dart';
import '../../daily_plan/domain/usecases/save_plan_template.dart';
import '../../daily_plan/domain/usecases/set_plan_entry_done.dart';
import 'entities/ai_tool.dart';

/// Exposes daily-plan create/update/delete/complete as AI tools and executes
/// them against the daily-plan use cases (so AI-built plans get their reminders,
/// and completing one cancels its reminder).
///
/// A plan can repeat: when `create_plan_entry` is given a `repeat`, it creates a
/// recurring series ("habit") via [SavePlanTemplate] instead of a one-off entry.
/// `update_plan_entry`/`delete_plan_entry` take a `scope` so the model can act on
/// just one day or the whole series (mirroring the app's own edit/delete UI).
class PlanChatTools {
  PlanChatTools({
    required DailyPlanRepository dailyPlanRepository,
    required SavePlanEntry savePlanEntry,
    required DeletePlanEntry deletePlanEntry,
    required SetPlanEntryDone setPlanEntryDone,
    required SavePlanTemplate savePlanTemplate,
    required DeletePlanTemplate deletePlanTemplate,
    DateTime Function()? now,
  })  : _plan = dailyPlanRepository,
        _saver = savePlanEntry,
        _deleter = deletePlanEntry,
        _setDone = setPlanEntryDone,
        _saveTemplate = savePlanTemplate,
        _deleteTemplate = deletePlanTemplate,
        _now = now ?? DateTime.now;

  final DailyPlanRepository _plan;
  final SavePlanEntry _saver;
  final DeletePlanEntry _deleter;
  final SetPlanEntryDone _setDone;
  final SavePlanTemplate _saveTemplate;
  final DeletePlanTemplate _deleteTemplate;
  final DateTime Function() _now;

  static const _names = {
    'create_plan_entry',
    'update_plan_entry',
    'delete_plan_entry',
    'complete_plan_entry',
  };

  /// Tool names this set handles (for routing in `SendChatMessage`).
  Set<String> get toolNames => _names;

  static const _repeatDescription =
      'How the plan repeats: "none" (a one-off block, the default), "daily", '
      '"weekly" (needs "weekdays"), or "every_n_days" (needs "interval_days"). '
      'A repeating plan becomes a habit that shows up automatically on every '
      'matching day.';

  static const _weekdaysDescription =
      'For weekly repeats: the days it occurs, as an array of three-letter '
      'names (mon, tue, wed, thu, fri, sat, sun).';

  static const _scopeDescription =
      'For an entry that belongs to a repeating series: "this_day" (default) '
      'affects only this occurrence; "all" affects the whole series.';

  List<AiTool> get definitions => [
        AiTool(
          name: 'create_plan_entry',
          description:
              'Add a time block to a day\'s plan (a scheduled activity), '
              'optionally repeating it as a habit.',
          parameters: {
            'type': 'object',
            'properties': {
              'date': {
                'type': 'string',
                'description':
                    'Plan day as YYYY-MM-DD. Defaults to today if omitted. For '
                    'a repeating plan this is the day the series starts.',
              },
              'start_time': {
                'type': 'string',
                'description': 'Start time as HH:mm (24-hour), e.g. 09:30.',
              },
              'end_time': {
                'type': 'string',
                'description': 'Optional end time as HH:mm, after the start.',
              },
              'title': {'type': 'string', 'description': 'What to do'},
              'note': {'type': 'string', 'description': 'Optional details'},
              'color': {
                'type': 'integer',
                'description': 'Optional accent colour index 0-7.',
              },
              'repeat': {
                'type': 'string',
                'enum': ['none', 'daily', 'weekly', 'every_n_days'],
                'description': _repeatDescription,
              },
              'weekdays': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': _weekdaysDescription,
              },
              'interval_days': {
                'type': 'integer',
                'description':
                    'For "every_n_days": repeat every N days (>= 1).',
              },
              'end_date': {
                'type': 'string',
                'description':
                    'Optional last day of a repeating plan as YYYY-MM-DD '
                    '(omit for no end).',
              },
            },
            'required': ['start_time', 'title'],
          },
        ),
        AiTool(
          name: 'update_plan_entry',
          description:
              'Edit a plan entry. Only the provided fields change. For a '
              'repeating plan, set "scope" to choose this day or the whole '
              'series.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the entry'},
              'start_time': {'type': 'string', 'description': 'HH:mm'},
              'end_time': {
                'type': 'string',
                'description': 'HH:mm, or empty string to clear',
              },
              'title': {'type': 'string'},
              'note': {'type': 'string'},
              'color': {'type': 'integer', 'description': '0-7'},
              'scope': {
                'type': 'string',
                'enum': ['this_day', 'all'],
                'description': _scopeDescription,
              },
              'repeat': {
                'type': 'string',
                'enum': ['none', 'daily', 'weekly', 'every_n_days'],
                'description':
                    'With scope "all": change how the series repeats. $_repeatDescription',
              },
              'weekdays': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': _weekdaysDescription,
              },
              'interval_days': {
                'type': 'integer',
                'description': 'For "every_n_days": repeat every N days (>= 1).',
              },
              'end_date': {
                'type': 'string',
                'description':
                    'With scope "all": last day as YYYY-MM-DD, or empty string '
                    'to remove the end date.',
              },
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'delete_plan_entry',
          description:
              'Delete a plan entry. For a repeating plan, "scope" picks a '
              'single day or the whole series.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the entry'},
              'scope': {
                'type': 'string',
                'enum': ['this_day', 'all'],
                'description': _scopeDescription,
              },
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'complete_plan_entry',
          description:
              'Mark a plan entry as done (or not). Completing it cancels its '
              '"10 minutes before" reminder. Use this when the user says they '
              'finished a scheduled block.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the entry'},
              'done': {
                'type': 'boolean',
                'description': 'true to mark done (default), false to re-open.',
              },
            },
            'required': ['id'],
          },
        ),
      ];

  Future<String> execute(String name, Map<String, dynamic> args) async {
    try {
      return switch (name) {
        'create_plan_entry' => await _create(args),
        'update_plan_entry' => await _update(args),
        'delete_plan_entry' => await _delete(args),
        'complete_plan_entry' => await _complete(args),
        _ => 'Unknown tool: $name',
      };
    } catch (e) {
      return 'Tool $name failed: $e';
    }
  }

  Future<String> _create(Map<String, dynamic> args) async {
    final title = (args['title'] as String?)?.trim() ?? '';
    if (title.isEmpty) return 'Cannot create: title is required.';

    final start = _parseTime(args['start_time']);
    if (start == null) {
      return 'Cannot create: start_time must be HH:mm (24-hour).';
    }
    final end = _parseTime(args['end_time']);
    if (args['end_time'] != null &&
        (args['end_time'] as String).trim().isNotEmpty &&
        end == null) {
      return 'Cannot create: end_time must be HH:mm (24-hour).';
    }

    final date = _parseDate(args['date']) ?? _today();
    final repeat = _parseRepeat(args['repeat']);

    // A repeating plan becomes a recurring template (habit).
    if (repeat != null) {
      final weekdayMask = _weekdayMask(args['weekdays']);
      if (repeat == PlanRecurrence.weekly && weekdayMask == 0) {
        return 'Cannot create: weekly repeats need at least one weekday in '
            '"weekdays".';
      }
      final draft = PlanTemplateDraft(
        startMinute: start,
        endMinute: end,
        title: title,
        note: _parseString(args['note']),
        colorIndex: _parseColor(args['color']),
        recurrence: repeat,
        intervalDays: _parseInterval(args['interval_days']),
        weekdayMask: weekdayMask,
        startDate: date,
        endDate: _parseDate(args['end_date']),
      );
      final result = await _saveTemplate.create(draft, now: _now());
      return result.fold(
        (f) => 'Could not create repeating plan: ${f.message}',
        (t) => 'Created repeating plan "${t.title}" (${_describe(t)}).',
      );
    }

    final draft = PlanEntryDraft(
      date: date,
      startMinute: start,
      endMinute: end,
      title: title,
      note: _parseString(args['note']),
      colorIndex: _parseColor(args['color']),
    );

    final result = await _saver.create(draft);
    return result.fold(
      (f) => 'Could not create plan entry: ${f.message}',
      (e) => 'Added "${e.title}" to the plan (id: ${e.id}).',
    );
  }

  Future<String> _update(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot update: id is required.';

    final existing = await _plan.getEntry(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No plan entry found with id "$id".';

    int? start;
    if (args.containsKey('start_time')) {
      start = _parseTime(args['start_time']);
      if (start == null) return 'Cannot update: start_time must be HH:mm.';
    }
    final hasEnd = args.containsKey('end_time');
    final endRaw = (args['end_time'] as String?)?.trim() ?? '';
    final clearEnd = hasEnd && endRaw.isEmpty;
    int? end;
    if (hasEnd && !clearEnd) {
      end = _parseTime(args['end_time']);
      if (end == null) return 'Cannot update: end_time must be HH:mm.';
    }

    // Editing the whole series (only meaningful for a recurring occurrence).
    final scopeAll = (args['scope'] as String?)?.trim() == 'all';
    if (scopeAll && current.isRecurring) {
      return _updateSeries(
        current.templateId!,
        args: args,
        start: start,
        hasEnd: hasEnd,
        clearEnd: clearEnd,
        end: end,
      );
    }

    final updated = current.copyWith(
      startMinute: start,
      endMinute: hasEnd ? () => clearEnd ? null : end : null,
      title: args.containsKey('title')
          ? (_parseString(args['title']) ?? current.title)
          : null,
      note: args.containsKey('note') ? () => _parseString(args['note']) : null,
      colorIndex:
          args.containsKey('color') ? _parseColor(args['color']) : null,
    );

    final result = await _saver.update(updated);
    return result.fold(
      (f) => 'Could not update plan entry: ${f.message}',
      (e) => 'Updated "${e.title}" (id: ${e.id}).',
    );
  }

  Future<String> _updateSeries(
    String templateId, {
    required Map<String, dynamic> args,
    required int? start,
    required bool hasEnd,
    required bool clearEnd,
    required int? end,
  }) async {
    final templateResult = await _plan.getTemplate(templateId);
    final template = templateResult.valueOrNull;
    if (template == null) {
      return 'This plan is no longer part of a repeating series.';
    }

    final repeat = _parseRepeat(args['repeat']);
    final recurrence = repeat ?? template.recurrence;
    var weekdayMask = template.weekdayMask;
    if (args.containsKey('weekdays')) weekdayMask = _weekdayMask(args['weekdays']);
    if (recurrence == PlanRecurrence.weekly && weekdayMask == 0) {
      return 'Cannot update: weekly repeats need at least one weekday.';
    }

    final hasEndDate = args.containsKey('end_date');
    final endDateRaw = (args['end_date'] as String?)?.trim() ?? '';
    final clearEndDate = hasEndDate && endDateRaw.isEmpty;

    final updated = template.copyWith(
      startMinute: start,
      endMinute: hasEnd ? () => clearEnd ? null : end : null,
      title: args.containsKey('title')
          ? (_parseString(args['title']) ?? template.title)
          : null,
      note: args.containsKey('note') ? () => _parseString(args['note']) : null,
      colorIndex:
          args.containsKey('color') ? _parseColor(args['color']) : null,
      recurrence: recurrence,
      intervalDays:
          args.containsKey('interval_days') ? _parseInterval(args['interval_days']) : null,
      weekdayMask: weekdayMask,
      endDate: hasEndDate
          ? () => clearEndDate ? null : _parseDate(args['end_date'])
          : null,
    );

    final result = await _saveTemplate.update(updated, now: _now());
    return result.fold(
      (f) => 'Could not update repeating plan: ${f.message}',
      (t) => 'Updated repeating plan "${t.title}" (${_describe(t)}).',
    );
  }

  Future<String> _delete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot delete: id is required.';

    final existing = await _plan.getEntry(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No plan entry found with id "$id".';

    final scopeAll = (args['scope'] as String?)?.trim() == 'all';

    if (current.isRecurring && scopeAll) {
      final result = await _deleteTemplate.call(current.templateId!, now: _now());
      return result.fold(
        (f) => 'Could not delete the repeating plan: ${f.message}',
        (_) => 'Deleted the repeating plan "${current.title}" and its upcoming '
            'occurrences.',
      );
    }

    // A single occurrence of a series is tombstoned so it doesn't reappear;
    // a one-off entry is removed outright.
    final result = await _deleter.call(id, skipOnly: current.isRecurring);
    return result.fold(
      (f) => 'Could not delete plan entry: ${f.message}',
      (_) => current.isRecurring
          ? 'Removed "${current.title}" from this day only.'
          : 'Deleted "${current.title}" from the plan.',
    );
  }

  Future<String> _complete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot complete: id is required.';

    final existing = await _plan.getEntry(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No plan entry found with id "$id".';

    final done = args.containsKey('done') ? args['done'] == true : true;
    final result = await _setDone(id, done);
    return result.fold(
      (f) => 'Could not update plan entry: ${f.message}',
      (_) => done
          ? 'Marked "${current.title}" done.'
          : 'Re-opened "${current.title}".',
    );
  }

  /// Human-readable summary of a template's schedule, for tool replies.
  String _describe(PlanTemplate t) {
    final schedule = switch (t.recurrence) {
      PlanRecurrence.daily => 'every day',
      PlanRecurrence.weekly => 'weekly on ${_weekdayNamesFor(t.weekdayMask)}',
      PlanRecurrence.everyNDays => 'every ${t.intervalDays} days',
    };
    final end = t.endDate == null ? '' : ' until ${_date(t.endDate!)}';
    return 'repeats $schedule$end';
  }

  DateTime _today() {
    final n = _now();
    return DateTime(n.year, n.month, n.day);
  }

  DateTime? _parseDate(Object? value) {
    final s = (value as String?)?.trim();
    if (s == null || s.isEmpty) return null;
    final d = DateTime.tryParse(s);
    return d == null ? null : DateTime(d.year, d.month, d.day);
  }

  /// Parses an `HH:mm` (24-hour) string into minutes from midnight.
  int? _parseTime(Object? value) {
    final s = (value as String?)?.trim();
    if (s == null || s.isEmpty) return null;
    final parts = s.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0].trim());
    final m = int.tryParse(parts[1].trim());
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) {
      return null;
    }
    return h * 60 + m;
  }

  String? _parseString(Object? value) {
    final s = (value as String?)?.trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  int _parseColor(Object? value) {
    final v = switch (value) {
      final int i => i,
      final double d => d.round(),
      final String s => int.tryParse(s.trim()) ?? 0,
      _ => 0,
    };
    return v < 0 ? 0 : v % 8;
  }

  /// Maps a `repeat` argument to a recurrence, or null for "none"/absent.
  PlanRecurrence? _parseRepeat(Object? value) {
    final s = (value as String?)?.trim().toLowerCase();
    return switch (s) {
      'daily' => PlanRecurrence.daily,
      'weekly' => PlanRecurrence.weekly,
      'every_n_days' || 'everyndays' || 'every-n-days' =>
        PlanRecurrence.everyNDays,
      _ => null,
    };
  }

  int _parseInterval(Object? value) {
    final v = switch (value) {
      final int i => i,
      final double d => d.round(),
      final String s => int.tryParse(s.trim()) ?? 1,
      _ => 1,
    };
    return v < 1 ? 1 : v;
  }

  static const _weekdayNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  /// Parses a list of weekday tokens (names or 1-7) into a Mon..Sun bitmask.
  int _weekdayMask(Object? value) {
    if (value is! List) return 0;
    var mask = 0;
    for (final item in value) {
      final wd = _parseWeekday(item);
      if (wd != null) mask |= 1 << (wd - 1);
    }
    return mask;
  }

  int? _parseWeekday(Object? value) {
    if (value is int && value >= 1 && value <= 7) return value;
    final s = value.toString().trim().toLowerCase();
    if (s.isEmpty) return null;
    const names = {
      'mon': 1, 'monday': 1,
      'tue': 2, 'tues': 2, 'tuesday': 2,
      'wed': 3, 'weds': 3, 'wednesday': 3,
      'thu': 4, 'thur': 4, 'thurs': 4, 'thursday': 4,
      'fri': 5, 'friday': 5,
      'sat': 6, 'saturday': 6,
      'sun': 7, 'sunday': 7,
    };
    if (names.containsKey(s)) return names[s];
    final n = int.tryParse(s);
    return (n != null && n >= 1 && n <= 7) ? n : null;
  }

  String _weekdayNamesFor(int mask) {
    final days = [
      for (var i = 0; i < 7; i++)
        if (mask & (1 << i) != 0) _weekdayNames[i],
    ];
    return days.isEmpty ? 'no days' : days.join('/');
  }

  /// Date-only `yyyy-mm-dd`.
  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
