import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../gamification/domain/services/streak_calculator.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../entities/task_draft.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';
import 'create_task.dart';

/// Completes a task atomically with all its side effects (PRD §6.1, §6.2, §6.8):
///
/// 1. Marks the task completed (stamping `completedAt`).
/// 2. Awards the task's points to the user total.
/// 3. Advances the daily streak.
/// 4. Cancels the task's pending reminders.
/// 5. Prunes completed-task history to its cap.
/// 6. Spawns the next occurrence if the task is recurring (PRD §6.1 follow-up).
class CompleteTask {
  CompleteTask({
    required TaskRepository taskRepository,
    required GamificationRepository gamificationRepository,
    required StreakCalculator streakCalculator,
    required NotificationScheduler notifications,
    required CreateTask createTask,
  })  : _tasks = taskRepository,
        _gamification = gamificationRepository,
        _streaks = streakCalculator,
        _scheduler = notifications,
        _create = createTask;

  final TaskRepository _tasks;
  final GamificationRepository _gamification;
  final StreakCalculator _streaks;
  final NotificationScheduler _scheduler;
  final CreateTask _create;

  Future<Result<Task>> call(String taskId, {DateTime? now}) async {
    final completedAt = now ?? DateTime.now();

    final taskResult = await _tasks.getTask(taskId);
    if (taskResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final task = (taskResult as Success<Task>).value;

    if (task.status == TaskStatus.completed) {
      return const FailureResult(
        ValidationFailure('Task is already completed.'),
      );
    }

    // 1. Mark completed.
    final completed = await _tasks.markCompleted(taskId, completedAt);
    if (completed case FailureResult(:final failure)) {
      return FailureResult(failure);
    }

    // 2. Award points.
    await _gamification.addPoints(task.points);

    // 3. Advance streak.
    final statsResult = await _gamification.getStats();
    if (statsResult case Success(value: final stats)) {
      final updated = _streaks.registerCompletion(stats, completedAt);
      await _gamification.updateStreak(
        currentStreak: updated.currentStreak,
        longestStreak: updated.longestStreak,
        lastCompletionDate: updated.lastCompletionDate!,
      );
    }

    // 4. Cancel reminders for this task, capturing their custom times so the
    //    next recurring occurrence can re-create them.
    var customReminderTimes = <DateTime>[];
    final reminders = await _tasks.getReminders(taskId);
    if (reminders case Success(value: final list)) {
      customReminderTimes = list
          .where((r) => !r.isDefault)
          .map((r) => r.remindAt)
          .toList();
      await _scheduler.cancelForTask(taskId, list);
      await _tasks.replaceReminders(taskId, const []);
    }

    // 5. Keep history bounded.
    await _tasks.pruneCompletedHistory();

    // 6. Spawn the next occurrence for recurring tasks.
    if (task.recurrence.repeats) {
      await _spawnNext(task, customReminderTimes);
    }

    return Success((completed as Success<Task>).value);
  }

  /// Creates the next occurrence of a recurring [task], shifting the deadline
  /// (and any custom reminders) forward by one recurrence period.
  Future<void> _spawnNext(Task task, List<DateTime> customReminderTimes) async {
    final oldDeadline = task.deadline;
    DateTime? nextDeadline;
    var reminderTimes = const <DateTime>[];

    if (oldDeadline != null) {
      nextDeadline = task.recurrence.next(oldDeadline);
      final shift = nextDeadline.difference(oldDeadline);
      // Keep only future reminders relative to the new deadline.
      reminderTimes = customReminderTimes
          .map((t) => t.add(shift))
          .where((t) => t.isBefore(nextDeadline!))
          .toList();
    }

    await _create(
      TaskDraft(
        title: task.title,
        description: task.description,
        quadrant: task.quadrant,
        deadline: nextDeadline,
        points: task.points,
        recurrence: task.recurrence,
        reminderTimes: reminderTimes,
      ),
    );
  }
}
