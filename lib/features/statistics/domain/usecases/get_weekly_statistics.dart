import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';
import '../../../daily_plan/domain/entities/plan_entry.dart';
import '../../../daily_plan/domain/repositories/daily_plan_repository.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/weekly_statistics.dart';

/// Computes the weekly statistics view (PRD §6.8): daily-plan completion per
/// day for the dashboard focus, plus completed-task totals for the rewards
/// side and the chatbot context.
class GetWeeklyStatistics {
  GetWeeklyStatistics(this._tasks, this._plan);

  final TaskRepository _tasks;
  final DailyPlanRepository _plan;

  Future<Result<WeeklyStatistics>> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final today = DateTime(at.year, at.month, at.day);
    final windowDays = AppConstants.weeklyStatsWindowDays;
    final since = today.subtract(Duration(days: windowDays - 1));
    // Upper bound is exclusive end-of-today.
    final until = today.add(const Duration(days: 1));

    final result = await _tasks.getCompletedBetween(since, until);
    if (result case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final completed = (result as Success<List<Task>>).value;
    final pointsThisWeek =
        completed.fold<int>(0, (sum, task) => sum + task.points);

    final planDaily = <DailyCompletion>[];
    var planDone = 0, planTotal = 0;
    for (var i = 0; i < windowDays; i++) {
      final day = today.subtract(Duration(days: windowDays - 1 - i));
      final entries =
          (await _plan.entriesForDate(day)).valueOrNull ?? const <PlanEntry>[];
      final done = entries.where((e) => e.done).length;
      planDaily.add(DailyCompletion(date: day, count: done));
      planDone += done;
      planTotal += entries.length;
    }

    return Success(
      WeeklyStatistics(
        pointsThisWeek: pointsThisWeek,
        tasksCompletedThisWeek: completed.length,
        planDailyCompletions: planDaily,
        planDoneThisWeek: planDone,
        planTotalThisWeek: planTotal,
      ),
    );
  }
}
