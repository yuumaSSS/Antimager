import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';

/// Re-arms reminder notifications on app start (PRD §6.4).
///
/// The scheduler's reliable in-app timers (which fire reminders via the same
/// immediate `show()` path as overdue notifications) don't survive process
/// death, so this re-schedules every still-future reminder of every active task
/// when the app launches. Re-scheduling is idempotent (stable notification ids),
/// so it also harmlessly refreshes the AlarmManager backstop.
class RearmReminders {
  RearmReminders({
    required TaskRepository taskRepository,
    required NotificationScheduler notifications,
  })  : _tasks = taskRepository,
        _scheduler = notifications;

  final TaskRepository _tasks;
  final NotificationScheduler _scheduler;

  Future<void> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final tasks = await _tasks.watchByStatus(TaskStatus.active).first;
    for (final task in tasks) {
      final reminders = await _tasks.getReminders(task.id);
      for (final reminder in reminders.valueOrNull ?? const []) {
        if (reminder.remindAt.isAfter(at)) {
          await _scheduler.scheduleReminder(task, reminder);
        }
      }
    }
  }
}
