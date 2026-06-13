import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../entities/task_draft.dart';
import '../entities/task_reminder.dart';
import '../repositories/task_repository.dart';

/// Creates a task and schedules its reminders (PRD §6.1, §6.4).
///
/// Builds the reminder set from the draft: a default 1-hour-before reminder
/// (when a deadline exists) plus up to [AppConstants.maxRemindersPerTask]
/// user-defined times, then persists and schedules them.
class CreateTask {
  CreateTask({
    required TaskRepository taskRepository,
    required NotificationScheduler notifications,
    Uuid? uuid,
  })  : _tasks = taskRepository,
        _scheduler = notifications,
        _uuid = uuid ?? const Uuid();

  final TaskRepository _tasks;
  final NotificationScheduler _scheduler;
  final Uuid _uuid;

  Future<Result<Task>> call(TaskDraft draft) async {
    if (draft.reminderTimes.length > AppConstants.maxRemindersPerTask) {
      return const FailureResult(
        ValidationFailure('A task can have at most 3 custom reminders.'),
      );
    }

    final created = await _tasks.createTask(draft);
    if (created case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final task = (created as Success<Task>).value;

    final reminders = _buildReminders(task, draft);
    if (reminders.isNotEmpty) {
      await _tasks.replaceReminders(task.id, reminders);
      for (final reminder in reminders) {
        await _scheduler.scheduleReminder(task, reminder);
      }
    }

    return Success(task);
  }

  List<TaskReminder> _buildReminders(Task task, TaskDraft draft) {
    final deadline = task.deadline;
    if (deadline == null) return const [];

    final times = <DateTime>{
      // Default reminder: 1 hour before the deadline (PRD §6.4).
      deadline.subtract(AppConstants.defaultReminderLeadTime),
      ...draft.reminderTimes,
    }..removeWhere((t) => t.isBefore(DateTime.now()));

    final defaultTime = deadline.subtract(AppConstants.defaultReminderLeadTime);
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
