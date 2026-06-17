import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../entities/task_reminder.dart';
import '../repositories/task_repository.dart';

/// Owns the reminder set for a task (PRD §6.4): builds the default
/// 1-hour-before reminder plus the user's custom times, and keeps the
/// persisted rows and OS-scheduled notifications in sync.
///
/// Shared by [CreateTask] and [UpdateTask] (and the chatbot) so reminder logic
/// lives in exactly one place.
class TaskReminderService {
  TaskReminderService({
    required TaskRepository taskRepository,
    required NotificationScheduler notifications,
    Uuid? uuid,
  })  : _tasks = taskRepository,
        _scheduler = notifications,
        _uuid = uuid ?? const Uuid();

  final TaskRepository _tasks;
  final NotificationScheduler _scheduler;
  final Uuid _uuid;

  /// Cancels any existing reminders for [task], rebuilds the set from
  /// [customTimes] (plus the automatic default), then persists and schedules
  /// the result. Pass an empty list to keep only the default reminder; a task
  /// with no deadline ends up with no reminders at all.
  Future<void> resync(
    Task task,
    List<DateTime> customTimes, {
    DateTime? now,
  }) async {
    final existing = await _tasks.getReminders(task.id);
    if (existing.valueOrNull case final old?) {
      await _scheduler.cancelForTask(task.id, old);
    }

    final reminders = buildReminders(task, customTimes, now: now);
    await _tasks.replaceReminders(task.id, reminders);
    for (final reminder in reminders) {
      await _scheduler.scheduleReminder(task, reminder);
    }
  }

  /// Pure builder: the default (1-hour-before) reminder plus [customTimes],
  /// deduplicated and with already-past times dropped. Empty when the task has
  /// no deadline.
  List<TaskReminder> buildReminders(
    Task task,
    List<DateTime> customTimes, {
    DateTime? now,
  }) {
    final deadline = task.deadline;
    if (deadline == null) return const [];

    final cutoff = now ?? DateTime.now();
    final defaultTime = deadline.subtract(AppConstants.defaultReminderLeadTime);
    final times = <DateTime>{
      defaultTime,
      ...customTimes,
    }..removeWhere((t) => t.isBefore(cutoff));

    return times
        .map(
          (time) => TaskReminder(
            id: _uuid.v4(),
            taskId: task.id,
            remindAt: time,
            notificationId: _notificationIdFor(task.id, time),
            isDefault: time == defaultTime,
          ),
        )
        .toList();
  }

  /// Derives a stable 31-bit notification id from the task id and time.
  int _notificationIdFor(String taskId, DateTime time) {
    return Object.hash(taskId, time.millisecondsSinceEpoch) & 0x7fffffff;
  }
}
