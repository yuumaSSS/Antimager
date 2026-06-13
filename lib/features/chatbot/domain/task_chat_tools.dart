import '../../tasks/domain/entities/quadrant.dart';
import '../../tasks/domain/entities/task_draft.dart';
import '../../tasks/domain/repositories/task_repository.dart';
import '../../tasks/domain/usecases/create_task.dart';
import 'entities/ai_tool.dart';

/// Exposes task create/update/delete as AI tools and executes them against the
/// task layer (PRD §6.5). Create goes through [CreateTask] so reminders are
/// scheduled; update/delete go through the repository.
class TaskChatTools {
  TaskChatTools({
    required CreateTask createTask,
    required TaskRepository taskRepository,
  })  : _creator = createTask,
        _tasks = taskRepository;

  final CreateTask _creator;
  final TaskRepository _tasks;

  static const _quadrantValues = 'do_first, schedule, delegate, eliminate';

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
      ];

  /// Dispatches a tool call to the matching handler. Returns a short result
  /// string for the model (never throws — errors are returned as text).
  Future<String> execute(String name, Map<String, dynamic> args) async {
    try {
      return switch (name) {
        'create_task' => await _create(args),
        'update_task' => await _update(args),
        'delete_task' => await _delete(args),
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

    final draft = TaskDraft(
      title: title,
      description: _parseString(args['description']),
      quadrant: quadrant,
      points: points,
      deadline: _parseDate(args['deadline']),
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

    final updated = current.copyWith(
      title: args.containsKey('title')
          ? (_parseString(args['title']) ?? current.title)
          : null,
      description: args.containsKey('description')
          ? () => _parseString(args['description'])
          : null,
      quadrant: quadrant,
      points: points,
      deadline: args.containsKey('deadline')
          ? () => _parseDate(args['deadline'])
          : null,
    );

    final result = await _tasks.updateTask(updated);
    return result.fold(
      (f) => 'Could not update task: ${f.message}',
      (t) => 'Updated task "${t.title}" (id: ${t.id}).',
    );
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

  Quadrant? _parseQuadrant(Object? value) {
    return switch ((value as String?)?.trim().toLowerCase()) {
      'do_first' || 'dofirst' => Quadrant.doFirst,
      'schedule' => Quadrant.schedule,
      'delegate' => Quadrant.delegate,
      'eliminate' => Quadrant.eliminate,
      _ => null,
    };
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
}
