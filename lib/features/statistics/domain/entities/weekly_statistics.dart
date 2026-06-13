import '../../../tasks/domain/entities/quadrant.dart';

/// Number of tasks completed on a single calendar day.
class DailyCompletion {
  const DailyCompletion({required this.date, required this.count});

  final DateTime date;
  final int count;
}

/// Aggregated weekly statistics for the dashboard (PRD §6.8).
class WeeklyStatistics {
  const WeeklyStatistics({
    required this.dailyCompletions,
    required this.quadrantDistribution,
    required this.pointsThisWeek,
    required this.tasksCompletedThisWeek,
  });

  /// One entry per day over the last 7 days, oldest first.
  final List<DailyCompletion> dailyCompletions;

  /// Count of completed tasks grouped by quadrant (for the donut chart).
  final Map<Quadrant, int> quadrantDistribution;

  /// Total points earned from tasks completed this week.
  final int pointsThisWeek;

  /// Total tasks completed this week.
  final int tasksCompletedThisWeek;

  /// An all-zero snapshot used while data loads.
  factory WeeklyStatistics.empty(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return WeeklyStatistics(
      dailyCompletions: List.generate(
        7,
        (i) => DailyCompletion(
          date: today.subtract(Duration(days: 6 - i)),
          count: 0,
        ),
      ),
      quadrantDistribution: {for (final q in Quadrant.values) q: 0},
      pointsThisWeek: 0,
      tasksCompletedThisWeek: 0,
    );
  }
}
