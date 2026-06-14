import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';
import '../services/task_reminder_service.dart';

/// Updates a task and re-syncs its reminders (PRD §6.1, §6.4).
///
/// Unlike a bare repository update this reschedules notifications, so changing
/// (or clearing) a deadline correctly moves the default reminder.
///
/// [reminderTimes] is the full set of custom reminder times to keep:
/// - a list replaces the existing custom reminders;
/// - `null` preserves whatever custom reminders the task already has (still
///   rescheduling them against the new deadline).
/// The automatic 1-hour-before reminder is always managed for you.
class UpdateTask {
  UpdateTask({
    required TaskRepository taskRepository,
    required NotificationScheduler notifications,
    Uuid? uuid,
  })  : _tasks = taskRepository,
        _reminders = TaskReminderService(
          taskRepository: taskRepository,
          notifications: notifications,
          uuid: uuid,
        );

  final TaskRepository _tasks;
  final TaskReminderService _reminders;

  Future<Result<Task>> call(Task task, {List<DateTime>? reminderTimes}) async {
    if (reminderTimes != null &&
        reminderTimes.length > AppConstants.maxRemindersPerTask) {
      return const FailureResult(
        ValidationFailure('A task can have at most 3 custom reminders.'),
      );
    }

    final result = await _tasks.updateTask(task);
    if (result case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final updated = (result as Success<Task>).value;

    final customTimes = reminderTimes ?? await _existingCustomTimes(updated.id);
    await _reminders.resync(updated, customTimes);
    return Success(updated);
  }

  /// The task's current non-default reminder times, so an update that doesn't
  /// touch reminders preserves them.
  Future<List<DateTime>> _existingCustomTimes(String taskId) async {
    final existing = await _tasks.getReminders(taskId);
    return (existing.valueOrNull ?? const [])
        .where((r) => !r.isDefault)
        .map((r) => r.remindAt)
        .toList();
  }
}
