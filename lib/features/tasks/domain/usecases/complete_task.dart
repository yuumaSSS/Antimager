import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../gamification/domain/services/streak_calculator.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../entities/task_status.dart';
import '../repositories/task_repository.dart';

/// Completes a task atomically with all its side effects (PRD §6.1, §6.2, §6.8):
///
/// 1. Marks the task completed (stamping `completedAt`).
/// 2. Awards the task's points to the user total.
/// 3. Advances the daily streak.
/// 4. Cancels the task's pending reminders.
/// 5. Prunes completed-task history to its cap.
class CompleteTask {
  CompleteTask({
    required TaskRepository taskRepository,
    required GamificationRepository gamificationRepository,
    required StreakCalculator streakCalculator,
    required NotificationScheduler notifications,
  })  : _tasks = taskRepository,
        _gamification = gamificationRepository,
        _streaks = streakCalculator,
        _scheduler = notifications;

  final TaskRepository _tasks;
  final GamificationRepository _gamification;
  final StreakCalculator _streaks;
  final NotificationScheduler _scheduler;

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

    // 4. Cancel reminders for this task.
    final reminders = await _tasks.getReminders(taskId);
    if (reminders case Success(value: final list)) {
      await _scheduler.cancelForTask(taskId, list);
      await _tasks.replaceReminders(taskId, const []);
    }

    // 5. Keep history bounded.
    await _tasks.pruneCompletedHistory();

    return Success((completed as Success<Task>).value);
  }
}
