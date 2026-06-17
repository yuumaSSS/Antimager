import '../../../core/constants/app_constants.dart';
import '../../achievements/domain/usecases/evaluate_achievements.dart';
import '../../tasks/domain/entities/quadrant.dart';
import '../../tasks/domain/entities/recurrence.dart';
import '../../tasks/domain/entities/task_draft.dart';
import '../../tasks/domain/repositories/task_repository.dart';
import '../../tasks/domain/usecases/complete_task.dart';
import '../../tasks/domain/usecases/create_task.dart';
import '../../tasks/domain/usecases/update_task.dart';
import 'entities/ai_tool.dart';

/// Exposes task create/update/delete/complete as AI tools and executes them
/// against the task layer (PRD §6.5). Create/update/complete go through their
/// use cases so points, streaks and reminders stay in sync; delete goes through
/// the repository.
class TaskChatTools {
  TaskChatTools({
    required CreateTask createTask,
    required UpdateTask updateTask,
    required CompleteTask completeTask,
    required TaskRepository taskRepository,
    EvaluateAchievements? evaluateAchievements,
  })  : _creator = createTask,
        _updater = updateTask,
        _completer = completeTask,
        _tasks = taskRepository,
        _evaluator = evaluateAchievements;

  final CreateTask _creator;
  final UpdateTask _updater;
  final CompleteTask _completer;
  final TaskRepository _tasks;

  /// Optional: when set, runs after a successful completion so newly earned
  /// achievements are persisted (mirrors the UI completion sites).
  final EvaluateAchievements? _evaluator;

  static const _quadrantValues = 'do_first, schedule, delegate, eliminate';
  static const _recurrenceValues = 'none, daily, weekly, monthly';

  /// Tool definitions advertised to the model.
  List<AiTool> get definitions => [
        AiTool(
          name: 'create_task',
          description: 'Create a new task on the Eisenhower board.',
          parameters: {
            'type': 'object',
            'properties': {
              'title': {'type': 'string', 'description': 'Task title'},
              'description': {
                'type': 'string',
                'description': 'Optional details',
              },
              'quadrant': {
                'type': 'string',
                'enum': ['do_first', 'schedule', 'delegate', 'eliminate'],
                'description': 'Eisenhower quadrant ($_quadrantValues)',
              },
              'points': {
                'type': 'integer',
                'description': 'Game points, 1-10',
              },
              'deadline': {
                'type': 'string',
                'description': 'Optional ISO-8601 deadline, e.g. 2026-06-20T17:00:00',
              },
              'reminders': {
                'type': 'array',
                'items': {'type': 'string'},
                'description':
                    'Optional custom reminder times (ISO-8601), up to 3, all '
                    'before the deadline. A default reminder 1 hour before the '
                    'deadline is always added automatically.',
              },
              'recurrence': {
                'type': 'string',
                'enum': ['none', 'daily', 'weekly', 'monthly'],
                'description':
                    'How the task repeats ($_recurrenceValues). When a recurring '
                    'task is completed, the next occurrence is created '
                    'automatically. Defaults to none.',
              },
              'subtasks': {
                'type': 'array',
                'items': {'type': 'string'},
                'description':
                    'Optional checklist item titles to create with the task.',
              },
            },
            'required': ['title', 'quadrant', 'points'],
          },
        ),
        AiTool(
          name: 'update_task',
          description:
              'Edit an existing task. Only the provided fields are changed.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the task to edit'},
              'title': {'type': 'string'},
              'description': {'type': 'string'},
              'quadrant': {
                'type': 'string',
                'enum': ['do_first', 'schedule', 'delegate', 'eliminate'],
              },
              'points': {'type': 'integer', 'description': '1-10'},
              'deadline': {
                'type': 'string',
                'description': 'ISO-8601, or empty string to clear',
              },
              'reminders': {
                'type': 'array',
                'items': {'type': 'string'},
                'description':
                    'Full list of custom reminder times (ISO-8601) to keep, '
                    'replacing the existing ones. Empty array clears all custom '
                    'reminders. Omit to leave reminders unchanged. The '
                    '1-hour-before default is always managed automatically.',
              },
              'recurrence': {
                'type': 'string',
                'enum': ['none', 'daily', 'weekly', 'monthly'],
                'description': 'How the task repeats ($_recurrenceValues).',
              },
              'subtasks': {
                'type': 'array',
                'items': {'type': 'string'},
                'description':
                    'Full list of checklist item titles to keep, replacing the '
                    'existing ones. Empty array clears the checklist. Omit to '
                    'leave it unchanged.',
              },
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'delete_task',
          description: 'Delete a task permanently.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {'type': 'string', 'description': 'Id of the task to delete'},
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'complete_task',
          description:
              'Mark a task as completed. This awards its points, advances the '
              'daily streak, clears its reminders, and (for a recurring task) '
              'spawns the next occurrence. Use this when the user says they '
              'finished or did a task — do not delete it instead.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {
                'type': 'string',
                'description': 'Id of the task to complete',
              },
            },
            'required': ['id'],
          },
        ),
        AiTool(
          name: 'set_subtask',
          description:
              'Check off (or re-open) a single checklist item on a task. Use '
              'the subtask id shown next to the item in the task list. To add, '
              'rename, or remove checklist items instead, use update_task\'s '
              '"subtasks" field.',
          parameters: {
            'type': 'object',
            'properties': {
              'id': {
                'type': 'string',
                'description': 'Id of the subtask (checklist item)',
              },
              'done': {
                'type': 'boolean',
                'description': 'true to check it off (default), false to re-open.',
              },
            },
            'required': ['id'],
          },
        ),
      ];

  /// Dispatches a tool call to the matching handler. Returns a short result
  /// string for the model (never throws — errors are returned as text).
  Future<String> execute(String name, Map<String, dynamic> args) async {
    try {
      return switch (name) {
        'create_task' => await _create(args),
        'update_task' => await _update(args),
        'delete_task' => await _delete(args),
        'complete_task' => await _complete(args),
        'set_subtask' => await _setSubtask(args),
        _ => 'Unknown tool: $name',
      };
    } catch (e) {
      return 'Tool $name failed: $e';
    }
  }

  Future<String> _create(Map<String, dynamic> args) async {
    final title = (args['title'] as String?)?.trim() ?? '';
    if (title.isEmpty) return 'Cannot create: title is required.';

    final quadrant = _parseQuadrant(args['quadrant']);
    if (quadrant == null) {
      return 'Cannot create: quadrant must be one of $_quadrantValues.';
    }
    final points = _parseInt(args['points']);
    if (points == null || points < 1 || points > 10) {
      return 'Cannot create: points must be an integer 1-10.';
    }

    final recurrence = _parseRecurrence(args['recurrence']);
    if (args.containsKey('recurrence') && recurrence == null) {
      return 'Cannot create: recurrence must be one of $_recurrenceValues.';
    }

    final draft = TaskDraft(
      title: title,
      description: _parseString(args['description']),
      quadrant: quadrant,
      points: points,
      deadline: _parseDate(args['deadline']),
      recurrence: recurrence ?? Recurrence.none,
      reminderTimes: _parseDateList(args['reminders']),
      subtaskTitles: _parseStringList(args['subtasks']),
    );

    final result = await _creator(draft);
    return result.fold(
      (f) => 'Could not create task: ${f.message}',
      (t) => 'Created task "${t.title}" (id: ${t.id}).',
    );
  }

  Future<String> _update(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot update: id is required.';

    final existing = await _tasks.getTask(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No task found with id "$id".';

    final points = args.containsKey('points') ? _parseInt(args['points']) : null;
    if (args.containsKey('points') &&
        (points == null || points < 1 || points > 10)) {
      return 'Cannot update: points must be an integer 1-10.';
    }
    Quadrant? quadrant;
    if (args.containsKey('quadrant')) {
      quadrant = _parseQuadrant(args['quadrant']);
      if (quadrant == null) {
        return 'Cannot update: quadrant must be one of $_quadrantValues.';
      }
    }
    Recurrence? recurrence;
    if (args.containsKey('recurrence')) {
      recurrence = _parseRecurrence(args['recurrence']);
      if (recurrence == null) {
        return 'Cannot update: recurrence must be one of $_recurrenceValues.';
      }
    }

    final updated = current.copyWith(
      title: args.containsKey('title')
          ? (_parseString(args['title']) ?? current.title)
          : null,
      description: args.containsKey('description')
          ? () => _parseString(args['description'])
          : null,
      quadrant: quadrant,
      points: points,
      recurrence: recurrence,
      deadline: args.containsKey('deadline')
          ? () => _parseDate(args['deadline'])
          : null,
    );

    // Only touch reminders when the model passed them; otherwise preserve.
    final reminderTimes =
        args.containsKey('reminders') ? _parseDateList(args['reminders']) : null;
    if (reminderTimes != null &&
        reminderTimes.length > AppConstants.maxRemindersPerTask) {
      return 'Cannot update: at most ${AppConstants.maxRemindersPerTask} '
          'custom reminders are allowed.';
    }

    final result = await _updater(updated, reminderTimes: reminderTimes);
    if (result.valueOrNull == null) {
      return 'Could not update task: ${result.failureOrNull?.message}';
    }

    // Replace the checklist only when the model passed "subtasks".
    if (args.containsKey('subtasks')) {
      await _tasks.replaceSubtasks(id, _parseStringList(args['subtasks']));
    }

    final t = result.valueOrNull!;
    return 'Updated task "${t.title}" (id: ${t.id}).';
  }

  Future<String> _delete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot delete: id is required.';

    final existing = await _tasks.getTask(id);
    final current = existing.valueOrNull;
    if (current == null) return 'No task found with id "$id".';

    final result = await _tasks.deleteTask(id);
    return result.fold(
      (f) => 'Could not delete task: ${f.message}',
      (_) => 'Deleted task "${current.title}".',
    );
  }

  Future<String> _complete(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot complete: id is required.';

    final result = await _completer(id);
    if (result.valueOrNull == null) {
      return 'Could not complete task: ${result.failureOrNull?.message}';
    }

    // Persist any newly earned achievements (best-effort; ignore failures).
    await _evaluator?.call();

    final t = result.valueOrNull!;
    return 'Completed task "${t.title}" — awarded ${t.points} points.';
  }

  Future<String> _setSubtask(Map<String, dynamic> args) async {
    final id = (args['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) return 'Cannot update subtask: id is required.';

    final done = args.containsKey('done') ? args['done'] == true : true;
    final result = await _tasks.setSubtaskDone(id, done);
    return result.fold(
      (f) => 'Could not update subtask: ${f.message}',
      (_) => done ? 'Checked off the item.' : 'Re-opened the item.',
    );
  }

  Quadrant? _parseQuadrant(Object? value) {
    return switch ((value as String?)?.trim().toLowerCase()) {
      'do_first' || 'dofirst' => Quadrant.doFirst,
      'schedule' => Quadrant.schedule,
      'delegate' => Quadrant.delegate,
      'eliminate' => Quadrant.eliminate,
      _ => null,
    };
  }

  Recurrence? _parseRecurrence(Object? value) {
    return switch ((value as String?)?.trim().toLowerCase()) {
      'none' || '' => Recurrence.none,
      'daily' => Recurrence.daily,
      'weekly' => Recurrence.weekly,
      'monthly' => Recurrence.monthly,
      _ => null,
    };
  }

  /// Parses an array of strings, trimming and dropping empty entries.
  List<String> _parseStringList(Object? value) {
    if (value is! List) return const [];
    return value
        .map((e) => (e as Object?)?.toString().trim() ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
  }

  int? _parseInt(Object? value) => switch (value) {
        final int v => v,
        final double v => v.round(),
        final String v => int.tryParse(v.trim()),
        _ => null,
      };

  /// Returns the trimmed string, or null for null/empty.
  String? _parseString(Object? value) {
    final s = (value as String?)?.trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  DateTime? _parseDate(Object? value) {
    final s = (value as String?)?.trim();
    if (s == null || s.isEmpty) return null;
    return DateTime.tryParse(s);
  }

  /// Parses an array of ISO-8601 strings into dates, skipping unparseable ones.
  List<DateTime> _parseDateList(Object? value) {
    if (value is! List) return const [];
    return value
        .map(_parseDate)
        .whereType<DateTime>()
        .toList();
  }
}
