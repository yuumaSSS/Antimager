import '../../../tasks/domain/entities/quadrant.dart';
import '../../../tasks/domain/entities/task.dart';

/// Builds the system-context string handed to the AI from the user's active
/// tasks (PRD §6.5 — title, quadrant, deadline, points).
class TaskContextBuilder {
  const TaskContextBuilder();

  static const _quadrantLabels = {
    Quadrant.doFirst: 'Do First (Important & Urgent)',
    Quadrant.schedule: 'Schedule (Important & Not Urgent)',
    Quadrant.delegate: 'Delegate (Not Important & Urgent)',
    Quadrant.eliminate: 'Eliminate (Not Important & Not Urgent)',
  };

  static const _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  /// [now] is the device's current local time, injected so the model can
  /// resolve relative dates and set deadlines correctly (its training data has
  /// a stale notion of "today").
  ///
  /// [customReminders] maps a task id to its user-defined reminder times (the
  /// automatic 1-hour-before reminder is implied and not listed), so the model
  /// can see, change, or clear them.
  String build(
    List<Task> activeTasks, {
    required DateTime now,
    Map<String, List<DateTime>> customReminders = const {},
  }) {
    final buffer = StringBuffer()
      ..writeln(
        'You are Antimager, a friendly productivity assistant that helps the '
        'user prioritise work using the Eisenhower Matrix. Be concise, '
        'encouraging, and action-oriented.',
      )
      ..writeln()
      ..writeln(
        'The current date and time, in the user\'s local timezone, is '
        '${now.toIso8601String()} (${_weekdays[now.weekday - 1]}). Treat this '
        'as "now" — use it for relative dates like today, tomorrow, or this '
        'week, and when choosing deadlines. Do not rely on your own notion of '
        'the current date.',
      )
      ..writeln()
      ..writeln(
        'You can manage the task list with the create_task, update_task, and '
        'delete_task tools. When the user asks to add, change, or remove a '
        'task, call the matching tool — do not just describe the change. To '
        'edit or delete a task, use its exact id from the list below. '
        'Quadrant values: do_first, schedule, delegate, eliminate. Points are '
        '1–10. Deadlines are ISO-8601. Every task with a deadline is '
        'automatically reminded 1 hour before it; you can add up to 3 extra '
        'custom reminders via the "reminders" field (ISO-8601 times before the '
        'deadline). On update_task, "reminders" replaces the custom reminders '
        'shown below — pass an empty array to clear them, or omit it to keep '
        'them. After acting, briefly confirm what you did.',
      )
      ..writeln();

    if (activeTasks.isEmpty) {
      buffer.writeln('The user currently has no active tasks.');
      return buffer.toString();
    }

    buffer.writeln('Active tasks:');
    for (final task in activeTasks) {
      final deadline = task.deadline != null
          ? task.deadline!.toIso8601String()
          : 'no deadline';
      final reminders = customReminders[task.id] ?? const [];
      final reminderText = reminders.isEmpty
          ? ''
          : ' | custom reminders: '
              '${reminders.map((r) => r.toIso8601String()).join(', ')}';
      buffer.writeln(
        '- id: ${task.id} | "${task.title}" | ${_quadrantLabels[task.quadrant]} '
        '| deadline: $deadline | worth ${task.points} points$reminderText',
      );
    }
    return buffer.toString();
  }
}
