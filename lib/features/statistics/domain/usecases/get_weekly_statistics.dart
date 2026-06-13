import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/result.dart';
import '../../../tasks/domain/entities/quadrant.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../entities/weekly_statistics.dart';

/// Computes the weekly statistics view from completed-task history (PRD §6.8).
class GetWeeklyStatistics {
  GetWeeklyStatistics(this._tasks);

  final TaskRepository _tasks;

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

    // Bucket completions by calendar day.
    final perDay = <DateTime, int>{
      for (var i = 0; i < windowDays; i++)
        today.subtract(Duration(days: windowDays - 1 - i)): 0,
    };
    final quadrantDist = {for (final q in Quadrant.values) q: 0};
    var pointsThisWeek = 0;

    for (final task in completed) {
      final completedAt = task.completedAt;
      if (completedAt == null) continue;
      final day = DateTime(completedAt.year, completedAt.month, completedAt.day);
      perDay[day] = (perDay[day] ?? 0) + 1;
      quadrantDist[task.quadrant] = (quadrantDist[task.quadrant] ?? 0) + 1;
      pointsThisWeek += task.points;
    }

    final daily = perDay.entries
        .map((e) => DailyCompletion(date: e.key, count: e.value))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    return Success(
      WeeklyStatistics(
        dailyCompletions: daily,
        quadrantDistribution: quadrantDist,
        pointsThisWeek: pointsThisWeek,
        tasksCompletedThisWeek: completed.length,
      ),
    );
  }
}
