import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../entities/task_draft.dart';
import '../repositories/task_repository.dart';
import '../services/task_reminder_service.dart';

/// Creates a task and schedules its reminders (PRD §6.1, §6.4).
///
/// Persists the task, then hands the reminder set (a default 1-hour-before
/// reminder plus up to [AppConstants.maxRemindersPerTask] user-defined times)
/// to [TaskReminderService].
class CreateTask {
  CreateTask({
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

    await _reminders.resync(task, draft.reminderTimes);
    return Success(task);
  }
}
