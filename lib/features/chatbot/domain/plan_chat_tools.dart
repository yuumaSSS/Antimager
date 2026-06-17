import '../../daily_plan/domain/entities/plan_entry.dart';
import '../../daily_plan/domain/repositories/daily_plan_repository.dart';
import '../../daily_plan/domain/usecases/delete_plan_entry.dart';
import '../../daily_plan/domain/usecases/save_plan_entry.dart';
import '../../daily_plan/domain/usecases/set_plan_entry_done.dart';
import 'entities/ai_tool.dart';

/// Exposes daily-plan create/update/delete/complete as AI tools and executes
/// them against the daily-plan use cases (so AI-built plans get their reminders,
/// and completing one cancels its reminder).
class PlanChatTools {
  PlanChatTools({
    required DailyPlanRepository dailyPlanRepository,
    required SavePlanEntry savePlanEntry,
    required DeletePlanEntry deletePlanEntry,
    required SetPlanEntryDone setPlanEntryDone,
    DateTime Function()? now,
  })  : _plan = dailyPlanRepository,
        _saver = savePlanEntry,
        _deleter = deletePlanEntry,
        _setDone = setPlanEntryDone,
        _now = now ?? DateTime.now;

  final DailyPlanRepository _plan;
  final SavePlanEntry _saver;
  final DeletePlanEntry _deleter;
  final SetPlanEntryDone _setDone;
  final DateTime Function() _now;

  static const _names = {
    'create_plan_entry',
    'update_plan_entry',
    'delete_plan_entry',
    'complete_plan_entry',
  };

  /// Tool names this set handles (for routing in `SendChatMessage`).
  Set<String> get toolNames => _names;

  List<AiTool> get definitions => [
        AiTool(
          name: 'create_plan_entry',
          description:
              'Add a time block to a day\'s plan (a scheduled activity).',
          parameters: {
            'type': 'object',
            'properties': {
              'date': {
                'type': 'string',
                'description':
                    'Plan day as YYYY-MM-DD. Defaults to today if omitted.',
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
            },
            'required': ['start_time', 'title'],
          },
        ),
        AiTool(
          name: 'update_plan_entry',
          description: 'Edit a plan entry. Only the provided fields change.',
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
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'delete_plan_entry',
          description: 'Delete a plan entry permanently.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the entry'},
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

    final draft = PlanEntryDraft(
      date: _parseDate(args['date']) ?? _today(),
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

  Future<String> _delete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot delete: id is required.';

    final existing = await _plan.getEntry(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No plan entry found with id "$id".';

    final result = await _deleter.call(id);
    return result.fold(
      (f) => 'Could not delete plan entry: ${f.message}',
      (_) => 'Deleted "${current.title}" from the plan.',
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
}
