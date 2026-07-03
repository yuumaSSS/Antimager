import '../../daily_plan/domain/entities/occurrence_ref.dart';
import '../../daily_plan/domain/entities/plan_entry.dart';
import '../../daily_plan/domain/entities/plan_location.dart';
import '../../daily_plan/domain/entities/plan_series.dart';
import '../../daily_plan/domain/entities/recurrence_rule.dart';
import '../../daily_plan/domain/repositories/daily_plan_repository.dart';
import '../../daily_plan/domain/usecases/delete_plan_entry.dart';
import '../../daily_plan/domain/usecases/delete_plan_series.dart';
import '../../daily_plan/domain/usecases/save_plan_entry.dart';
import '../../daily_plan/domain/usecases/save_plan_series.dart';
import '../../daily_plan/domain/usecases/set_plan_entry_done.dart';
import 'entities/ai_tool.dart';

/// Resolves a place query (name/address) to coordinates using the **device
/// geocoder** (the platform geocoder, NOT a billed Google Maps/Geocoding/Places
/// API — so it stays free). Returns null when nothing is found or lookup is
/// unavailable/offline. Lets the chatbot turn a place the user names ("Monas",
/// "the gym on Sudirman") into a map pin without the model guessing coordinates.
typedef PlaceGeocoder = Future<PlanLocation?> Function(String query);

/// Exposes daily-plan create/update/delete/complete as AI tools and executes
/// them against the daily-plan use cases (so AI-built plans get their reminders,
/// and completing one cancels its reminder).
///
/// A plan can repeat: `create_plan_entry` with a `repeat` creates a recurring
/// `PlanSeries` instead of a one-off entry. `update_plan_entry`/
/// `delete_plan_entry` take a `scope` (this_day / following / all) so the model
/// can act on one occurrence or the series — mirroring the app's own UI.
class PlanChatTools {
  PlanChatTools({
    required DailyPlanRepository dailyPlanRepository,
    required SavePlanEntry savePlanEntry,
    required DeletePlanEntry deletePlanEntry,
    required SetPlanEntryDone setPlanEntryDone,
    required SavePlanSeries savePlanSeries,
    required DeletePlanSeries deletePlanSeries,
    PlaceGeocoder? geocodePlace,
    DateTime Function()? now,
  })  : _plan = dailyPlanRepository,
        _saver = savePlanEntry,
        _deleter = deletePlanEntry,
        _setDone = setPlanEntryDone,
        _saveSeries = savePlanSeries,
        _deleteSeries = deletePlanSeries,
        _geocode = geocodePlace,
        _now = now ?? DateTime.now;

  final DailyPlanRepository _plan;
  final SavePlanEntry _saver;
  final DeletePlanEntry _deleter;
  final SetPlanEntryDone _setDone;
  final SavePlanSeries _saveSeries;
  final DeletePlanSeries _deleteSeries;
  final PlaceGeocoder? _geocode;
  final DateTime Function() _now;

  static const _names = {
    'create_plan_entry',
    'update_plan_entry',
    'delete_plan_entry',
    'complete_plan_entry',
    'search_location',
  };

  Set<String> get toolNames => _names;

  static const _repeatDescription =
      'How the plan repeats: "none" (a one-off block, the default), "daily", '
      '"weekly" (needs "weekdays"), or "monthly" (on the start date\'s day). A '
      'repeating plan becomes a habit that shows up automatically on every '
      'matching day.';

  static const _weekdaysDescription =
      'For weekly repeats: the days it occurs, as three-letter names '
      '(mon, tue, wed, thu, fri, sat, sun).';

  static const _intervalDescription =
      'Repeat every N periods: with "daily" every N days, "weekly" every N '
      'weeks, "monthly" every N months. Default 1.';

  static const _scopeDescription =
      'For an entry in a repeating series: "this_day" (default) affects only '
      'this occurrence; "following" affects this and all later ones; "all" '
      'affects the whole series.';

  static const _locationNameDescription =
      'Optional place name or address for this block (e.g. "Gym", "Monas '
      'Jakarta", "Jl. Sudirman 5"). Its coordinates are looked up automatically '
      'so it appears on the map — you normally do NOT need to provide '
      'latitude/longitude. On update, pass an empty string to remove the '
      'location.';

  static const _latitudeDescription =
      'Optional latitude (decimal degrees). Usually unnecessary — leave it out '
      'and the coordinates are resolved from "location_name". Only set it (with '
      '"longitude") to pin an exact point or override the lookup.';

  static const _longitudeDescription =
      'Optional longitude (decimal degrees), paired with "latitude". Usually '
      'unnecessary — see "latitude".';

  static const _linkDescription =
      'Optional URL attached to the block (meeting link, document, ticket…). '
      'The user opens it by double-tapping the plan card. On update, pass an '
      'empty string to remove it.';

  List<AiTool> get definitions => [
        AiTool(
          name: 'create_plan_entry',
          description:
              'Add a time block to a day\'s plan, optionally repeating it as a '
              'habit.',
          parameters: {
            'type': 'object',
            'properties': {
              'date': {
                'type': 'string',
                'description':
                    'Plan day as YYYY-MM-DD. Defaults to today. For a repeating '
                    'plan this is the day the series starts.',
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
              'location_name': {
                'type': 'string',
                'description': _locationNameDescription,
              },
              'latitude': {
                'type': 'number',
                'description': _latitudeDescription,
              },
              'longitude': {
                'type': 'number',
                'description': _longitudeDescription,
              },
              'link': {
                'type': 'string',
                'description': _linkDescription,
              },
              'repeat': {
                'type': 'string',
                'enum': ['none', 'daily', 'weekly', 'monthly'],
                'description': _repeatDescription,
              },
              'weekdays': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': _weekdaysDescription,
              },
              'interval': {
                'type': 'integer',
                'description': _intervalDescription,
              },
              'end_date': {
                'type': 'string',
                'description':
                    'Optional last day of a repeating plan as YYYY-MM-DD.',
              },
            },
            'required': ['start_time', 'title'],
          },
        ),
        AiTool(
          name: 'update_plan_entry',
          description:
              'Edit a plan entry. Only the provided fields change. For a '
              'repeating plan, set "scope" to choose this day, this and '
              'following, or the whole series.',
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
              'location_name': {
                'type': 'string',
                'description': _locationNameDescription,
              },
              'latitude': {
                'type': 'number',
                'description': _latitudeDescription,
              },
              'longitude': {
                'type': 'number',
                'description': _longitudeDescription,
              },
              'link': {
                'type': 'string',
                'description': _linkDescription,
              },
              'scope': {
                'type': 'string',
                'enum': ['this_day', 'following', 'all'],
                'description': _scopeDescription,
              },
              'repeat': {
                'type': 'string',
                'enum': ['none', 'daily', 'weekly', 'monthly'],
                'description':
                    'With scope "all"/"following": change how it repeats. $_repeatDescription',
              },
              'weekdays': {
                'type': 'array',
                'items': {'type': 'string'},
                'description': _weekdaysDescription,
              },
              'interval': {
                'type': 'integer',
                'description': _intervalDescription,
              },
              'end_date': {
                'type': 'string',
                'description':
                    'With scope "all"/"following": last day as YYYY-MM-DD, or '
                    'empty string to remove the end date.',
              },
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'delete_plan_entry',
          description:
              'Delete a plan entry. For a repeating plan, "scope" picks a '
              'single day, this and following, or the whole series.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {
                'type': 'string',
                'description':
                    'Id of the entry, or a habit\'s series id from the '
                    '"Recurring plans (habits)" list to act on the whole series.',
              },
              'scope': {
                'type': 'string',
                'enum': ['this_day', 'following', 'all'],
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
              '"10 minutes before" reminder. Use when the user finishes a '
              'scheduled block.',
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
        AiTool(
          name: 'search_location',
          description:
              'Look up a place by name or address on the map and return its '
              'coordinates (uses the device map/geocoder — free, no API key). '
              'Use it to find where a place is, or to confirm/disambiguate a '
              'location before adding it to a plan. Note: create_plan_entry and '
              'update_plan_entry already resolve a "location_name" on their own, '
              'so you only need this to answer "where is X?" or to verify a '
              'place first.',
          parameters: {
            'type': 'object',
            'properties': {
              'query': {
                'type': 'string',
                'description':
                    'Place name or address to look up, e.g. "Monas Jakarta" '
                    'or "Starbucks Senayan City".',
              },
            },
            'required': ['query'],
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
        'search_location' => await _searchLocation(args),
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
    if (end != null && end <= start) {
      return 'Cannot create: end_time must be after start_time.';
    }

    // Turn a named place into coordinates so it lands on the map (free geocoder).
    args = await _withResolvedCoords(args);

    final date = _parseDate(args['date']) ?? _today();
    final freq = _parseRepeat(args['repeat']);

    // A repeating plan becomes a recurring series (habit).
    if (freq != null) {
      final mask = _weekdayMask(args['weekdays']);
      if (freq == PlanFrequency.weekly && mask == 0) {
        return 'Cannot create: weekly repeats need at least one weekday in '
            '"weekdays".';
      }
      final draft = PlanSeriesDraft(
        startMinute: start,
        endMinute: end,
        title: title,
        note: _parseString(args['note']),
        colorIndex: _parseColor(args['color']),
        location: _parseLocation(args),
        link: _parseString(args['link']),
        rule: RecurrenceRule(
          frequency: freq,
          interval: _parseInterval(args['interval']),
          weekdayMask: mask,
          startDate: date,
          until: _parseDate(args['end_date']),
        ),
      );
      final result = await _saveSeries.create(draft);
      return result.fold(
        (f) => 'Could not create repeating plan: ${f.message}',
        (s) => 'Created repeating plan "${s.title}" (${_scheduleText(s.rule)}).',
      );
    }

    final draft = PlanEntryDraft(
      date: date,
      startMinute: start,
      endMinute: end,
      title: title,
      note: _parseString(args['note']),
      colorIndex: _parseColor(args['color']),
      location: _parseLocation(args),
      link: _parseString(args['link']),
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

    final current = (await _plan.getEntry(id)).valueOrNull;
    if (current == null) {
      // A bare series id (habit not occurring today): edit the whole series,
      // or "following" from today.
      final series = (await _plan.getSeries(id)).valueOrNull;
      if (series != null) {
        args = await _withResolvedCoords(args);
        final scope = (args['scope'] as String?)?.trim();
        final today = _today();
        final synthetic = PlanEntry(
          id: id,
          date: today,
          startMinute: series.startMinute,
          title: series.title,
          seriesId: series.id,
          occurrenceDate: today,
          createdAt: series.createdAt,
        );
        return _updateSeries(
          synthetic,
          scope == 'following' ? 'following' : 'all',
          args,
        );
      }
      return 'No plan entry found with id "$id".';
    }

    // Resolve a named place to coordinates before applying the location change.
    args = await _withResolvedCoords(args);

    final scope = (args['scope'] as String?)?.trim();
    if (current.isRecurring && (scope == 'all' || scope == 'following')) {
      return _updateSeries(current, scope!, args);
    }

    // Single-occurrence override (recurring this_day) or a one-off edit.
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

    final updated = current.copyWith(
      startMinute: start,
      endMinute: hasEnd ? () => clearEnd ? null : end : null,
      title: args.containsKey('title')
          ? (_parseString(args['title']) ?? current.title)
          : null,
      note: args.containsKey('note') ? () => _parseString(args['note']) : null,
      colorIndex:
          args.containsKey('color') ? _parseColor(args['color']) : null,
      location: _locationChange(args, current.location),
      link: args.containsKey('link')
          ? () => _parseString(args['link'])
          : null,
    );
    final result = await _saver.update(updated);
    return result.fold(
      (f) => 'Could not update plan entry: ${f.message}',
      (e) => 'Updated "${e.title}" (id: ${e.id}).',
    );
  }

  Future<String> _updateSeries(
    PlanEntry occurrence,
    String scope,
    Map<String, dynamic> args,
  ) async {
    final series = (await _plan.getSeries(occurrence.seriesId!)).valueOrNull;
    if (series == null) {
      return 'This plan is no longer part of a repeating series.';
    }

    // Content (series defaults overridden by any provided args).
    final title = args.containsKey('title')
        ? (_parseString(args['title']) ?? series.title)
        : series.title;
    final note =
        args.containsKey('note') ? _parseString(args['note']) : series.note;
    final colorIndex = args.containsKey('color')
        ? _parseColor(args['color'])
        : series.colorIndex;
    var start = series.startMinute;
    if (args.containsKey('start_time')) {
      final s = _parseTime(args['start_time']);
      if (s == null) return 'Cannot update: start_time must be HH:mm.';
      start = s;
    }
    int? end = series.endMinute;
    if (args.containsKey('end_time')) {
      final raw = (args['end_time'] as String?)?.trim() ?? '';
      if (raw.isEmpty) {
        end = null;
      } else {
        end = _parseTime(args['end_time']);
        if (end == null) return 'Cannot update: end_time must be HH:mm.';
      }
    }
    if (end != null && end <= start) {
      return 'Cannot update: end_time must be after start_time.';
    }

    // Rule (series rule, with any provided schedule args applied).
    final freq = _parseRepeat(args['repeat']) ?? series.rule.frequency;
    final interval = args.containsKey('interval')
        ? _parseInterval(args['interval'])
        : series.rule.interval;
    final mask = args.containsKey('weekdays')
        ? _weekdayMask(args['weekdays'])
        : series.rule.weekdayMask;
    if (freq == PlanFrequency.weekly && mask == 0) {
      return 'Cannot update: weekly repeats need at least one weekday.';
    }
    final until = args.containsKey('end_date')
        ? _parseDate(args['end_date'])
        : series.rule.until;

    // Resolve the location: a location change wins, otherwise keep the series'.
    final locChange = _locationChange(args, series.location);
    final location = locChange != null ? locChange() : series.location;
    final link =
        args.containsKey('link') ? _parseString(args['link']) : series.link;

    if (scope == 'all') {
      final updated = series.copyWith(
        startMinute: start,
        endMinute: () => end,
        title: title,
        note: () => note,
        colorIndex: colorIndex,
        location: () => location,
        link: () => link,
        rule: RecurrenceRule(
          frequency: freq,
          interval: interval,
          weekdayMask: mask,
          startDate: series.rule.startDate,
          until: until,
        ),
      );
      final result = await _saveSeries.update(updated);
      return result.fold(
        (f) => 'Could not update repeating plan: ${f.message}',
        (s) => 'Updated repeating plan "${s.title}" (${_scheduleText(s.rule)}).',
      );
    }

    // following
    final from = occurrence.occurrenceDate ?? occurrence.date;
    final result = await _saveSeries.splitFrom(
      original: series,
      fromDate: from,
      newPart: PlanSeriesDraft(
        startMinute: start,
        endMinute: end,
        title: title,
        note: note,
        colorIndex: colorIndex,
        location: location,
        link: link,
        rule: RecurrenceRule(
          frequency: freq,
          interval: interval,
          weekdayMask: mask,
          startDate: from,
          until: until,
        ),
      ),
    );
    return result.fold(
      (f) => 'Could not update repeating plan: ${f.message}',
      (s) => 'Updated this and following occurrences of "${s.title}" '
          '(${_scheduleText(s.rule)}).',
    );
  }

  Future<String> _delete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot delete: id is required.';

    final current = (await _plan.getEntry(id)).valueOrNull;
    if (current == null) {
      // The id may be a bare series id (a habit with no occurrence today, so it
      // has no occurrence id in the plan list). Act on the whole series.
      final series = (await _plan.getSeries(id)).valueOrNull;
      if (series != null) {
        final scope = (args['scope'] as String?)?.trim();
        if (scope == 'following') {
          final result = await _deleteSeries.endFrom(series.id, _today());
          return result.fold(
            (f) => 'Could not update the repeating plan: ${f.message}',
            (_) => 'Removed "${series.title}" from today onward.',
          );
        }
        final result = await _deleteSeries.all(series.id);
        return result.fold(
          (f) => 'Could not delete the repeating plan: ${f.message}',
          (_) => 'Deleted the repeating plan "${series.title}" entirely.',
        );
      }
      return 'No plan entry found with id "$id".';
    }

    if (current.isRecurring) {
      final scope = (args['scope'] as String?)?.trim();
      if (scope == 'all') {
        final result = await _deleteSeries.all(current.seriesId!);
        return result.fold(
          (f) => 'Could not delete the repeating plan: ${f.message}',
          (_) => 'Deleted the repeating plan "${current.title}" entirely.',
        );
      }
      if (scope == 'following') {
        final from = current.occurrenceDate ?? current.date;
        final result = await _deleteSeries.endFrom(current.seriesId!, from);
        return result.fold(
          (f) => 'Could not update the repeating plan: ${f.message}',
          (_) => 'Removed "${current.title}" from this day onward.',
        );
      }
      // this_day (default): cancel just this occurrence.
      final result = await _deleter.call(id);
      return result.fold(
        (f) => 'Could not delete plan entry: ${f.message}',
        (_) => 'Removed "${current.title}" from this day only.',
      );
    }

    final result = await _deleter.call(id);
    return result.fold(
      (f) => 'Could not delete plan entry: ${f.message}',
      (_) => 'Deleted "${current.title}" from the plan.',
    );
  }

  Future<String> _complete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot complete: id is required.';

    var current = (await _plan.getEntry(id)).valueOrNull;
    var targetId = id;
    if (current == null) {
      // A bare series id: complete today's occurrence of the habit, if any.
      final series = (await _plan.getSeries(id)).valueOrNull;
      if (series == null) return 'No plan entry found with id "$id".';
      final todayId = OccurrenceRef(seriesId: series.id, date: _today()).toId();
      current = (await _plan.getEntry(todayId)).valueOrNull;
      if (current == null) {
        return 'The habit "${series.title}" has no occurrence today to mark '
            'done. Tell me which day, or complete it on a day it occurs.';
      }
      targetId = todayId;
    }

    final title = current.title;
    final done = args.containsKey('done') ? args['done'] == true : true;
    final result = await _setDone(targetId, done);
    return result.fold(
      (f) => 'Could not update plan entry: ${f.message}',
      (_) => done ? 'Marked "$title" done.' : 'Re-opened "$title".',
    );
  }

  /// Human-readable schedule summary for tool replies.
  String _scheduleText(RecurrenceRule r) {
    final every = r.interval > 1 ? '${r.interval} ' : '';
    final base = switch (r.frequency) {
      PlanFrequency.daily =>
        r.interval > 1 ? 'every $every days' : 'every day',
      PlanFrequency.weekly =>
        'every ${every}week(s) on ${_weekdayNamesFor(r.weekdayMask)}',
      PlanFrequency.monthly =>
        r.interval > 1 ? 'every $every months' : 'every month',
    };
    final end = r.until == null ? '' : ' until ${_date(r.until!)}';
    return 'repeats $base$end';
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

  double? _parseDouble(Object? value) => switch (value) {
        final double d => d,
        final int i => i.toDouble(),
        final String s => double.tryParse(s.trim()),
        _ => null,
      };

  Future<String> _searchLocation(Map<String, dynamic> args) async {
    final query = _parseString(args['query']);
    if (query == null) return 'Cannot search: a "query" is required.';
    if (_geocode == null) {
      return 'Location lookup is unavailable on this device.';
    }
    final loc = await _geocode(query);
    if (loc == null) return 'No place found for "$query".';
    return 'Found "${loc.name ?? query}" at ${loc.coordinates} '
        '(latitude ${loc.latitude}, longitude ${loc.longitude}). When adding it '
        'to a plan you can just pass location_name "${loc.name ?? query}".';
  }

  /// When the args name a place but give no coordinates, resolve them via the
  /// device geocoder (free) so the block can be pinned on the map. Returns the
  /// args unchanged when coordinates are already present, no usable name is
  /// given (incl. the empty-string "clear location" case), lookup is
  /// unavailable, or nothing is found.
  Future<Map<String, dynamic>> _withResolvedCoords(
    Map<String, dynamic> args,
  ) async {
    if (!args.containsKey('location_name')) return args;
    final name = _parseString(args['location_name']);
    if (name == null) return args; // empty name = clear; don't geocode
    final hasCoords = _parseDouble(args['latitude']) != null &&
        _parseDouble(args['longitude']) != null;
    if (hasCoords || _geocode == null) return args;
    final loc = await _geocode(name);
    if (loc == null) return args; // not found → keep name only, no pin
    return {
      ...args,
      'latitude': loc.latitude,
      'longitude': loc.longitude,
    };
  }

  /// Builds a [PlanLocation] from create args. Needs both coordinates — a name
  /// alone can't be placed on the map — so returns null otherwise.
  PlanLocation? _parseLocation(Map<String, dynamic> args) {
    final lat = _parseDouble(args['latitude']);
    final lng = _parseDouble(args['longitude']);
    if (lat == null || lng == null) return null;
    return PlanLocation(
      latitude: lat,
      longitude: lng,
      name: _parseString(args['location_name']),
    );
  }

  /// Computes the location change for an update from [current]:
  /// returns null to keep it unchanged (no location args given), a closure that
  /// yields the new location, or one that clears it. A name-only change keeps
  /// the existing coordinates; clearing happens when an empty name is sent with
  /// no usable coordinates.
  PlanLocation? Function()? _locationChange(
    Map<String, dynamic> args,
    PlanLocation? current,
  ) {
    final hasAny = args.containsKey('location_name') ||
        args.containsKey('latitude') ||
        args.containsKey('longitude');
    if (!hasAny) return null;
    final name = args.containsKey('location_name')
        ? _parseString(args['location_name'])
        : current?.name;
    final lat = _parseDouble(args['latitude']) ?? current?.latitude;
    final lng = _parseDouble(args['longitude']) ?? current?.longitude;
    if (lat == null || lng == null) return () => null;
    return () => PlanLocation(latitude: lat, longitude: lng, name: name);
  }

  PlanFrequency? _parseRepeat(Object? value) {
    final s = (value as String?)?.trim().toLowerCase();
    return switch (s) {
      'daily' => PlanFrequency.daily,
      'weekly' => PlanFrequency.weekly,
      'monthly' => PlanFrequency.monthly,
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

  static const _weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  int _weekdayMask(Object? value) {
    if (value is! List) return 0;
    final weekdays = <int>{};
    for (final item in value) {
      final wd = _parseWeekday(item);
      if (wd != null) weekdays.add(wd);
    }
    return RecurrenceRule.maskFromWeekdays(weekdays);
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

  String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
