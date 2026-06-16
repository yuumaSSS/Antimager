import '../../tasks/domain/entities/task.dart';
import '../../tasks/domain/entities/task_reminder.dart';

/// Port for OS-level local notifications (PRD §6.4).
///
/// Declared in the domain so use cases depend on this abstraction rather than
/// the `flutter_local_notifications` plugin directly. The concrete adapter
/// lives in the data layer.
abstract interface class NotificationScheduler {
  /// Schedules a reminder notification for [task] at [reminder.remindAt].
  Future<void> scheduleReminder(Task task, TaskReminder reminder);

  /// Schedules a one-off notification with arbitrary [title]/[body] at [when]
  /// (used by daily-plan reminders). Uses the same reliable in-app-timer +
  /// AlarmManager backstop as task reminders.
  Future<void> scheduleAt({
    required int notificationId,
    required DateTime when,
    required String title,
    required String body,
  });

  /// Cancels a single scheduled notification by its OS id.
  Future<void> cancel(int notificationId);

  /// Cancels every reminder belonging to [taskId].
  Future<void> cancelForTask(String taskId, List<TaskReminder> reminders);

  /// Shows an immediate notification that a deadline-miss penalty was applied
  /// (PRD §6.4).
  Future<void> showPenaltyNotification(Task task, int penaltyPoints);

  /// Shows an immediate notification that the user now has enough points to
  /// redeem at least one reward (PRD §6.4).
  Future<void> showRewardAvailableNotification(int totalPoints);
}
