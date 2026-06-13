/// A scheduled reminder attached to a task (PRD §6.4).
class TaskReminder {
  const TaskReminder({
    required this.id,
    required this.taskId,
    required this.remindAt,
    required this.notificationId,
    this.isDefault = false,
  });

  final String id;
  final String taskId;
  final DateTime remindAt;

  /// OS-level notification id used to schedule/cancel via the platform.
  final int notificationId;

  /// Whether this is the auto-created default (1-hour-before) reminder.
  final bool isDefault;
}
