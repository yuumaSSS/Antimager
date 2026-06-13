import '../../../../core/utils/result.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../notifications/domain/notification_scheduler.dart';
import '../entities/task.dart';
import '../repositories/task_repository.dart';

/// Applies deadline-miss penalties exactly once per overdue task
/// (PRD §6.1, §6.2, §6.4).
///
/// For every active task whose deadline has passed and whose penalty has not
/// yet been applied:
/// 1. Deduct half the task's points (rounded down), flooring the total at 0.
/// 2. Mark the penalty as applied so it never repeats.
/// 3. Fire a penalty notification.
///
/// Intended to be run on app launch / resume and via the reminder callback.
class ProcessOverdueTasks {
  ProcessOverdueTasks({
    required TaskRepository taskRepository,
    required GamificationRepository gamificationRepository,
    required NotificationScheduler notifications,
  })  : _tasks = taskRepository,
        _gamification = gamificationRepository,
        _scheduler = notifications;

  final TaskRepository _tasks;
  final GamificationRepository _gamification;
  final NotificationScheduler _scheduler;

  /// Returns the list of tasks that were penalised in this run.
  Future<Result<List<Task>>> call({DateTime? now}) async {
    final at = now ?? DateTime.now();

    final overdueResult = await _tasks.findNewlyOverdue(at);
    if (overdueResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final overdue = (overdueResult as Success<List<Task>>).value;

    final penalised = <Task>[];
    for (final task in overdue) {
      final penalty = task.penaltyAmount;
      if (penalty > 0) {
        await _gamification.deductPoints(penalty);
        await _scheduler.showPenaltyNotification(task, penalty);
      }
      await _tasks.markPenaltyApplied(task.id);
      penalised.add(task);
    }

    return Success(penalised);
  }
}
