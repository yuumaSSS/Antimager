/// Number of items completed on a single calendar day.
class DailyCompletion {
  const DailyCompletion({required this.date, required this.count});

  final DateTime date;
  final int count;
}

/// Aggregated weekly statistics for the dashboard (PRD §6.8).
///
/// The completion focus is the daily plan ([planDailyCompletions],
/// [planDoneThisWeek], [planTotalThisWeek]); the task-based fields stay for
/// the rewards side (points come from Eisenhower tasks) and the chatbot
/// context.
class WeeklyStatistics {
  const WeeklyStatistics({
    required this.pointsThisWeek,
    required this.tasksCompletedThisWeek,
    required this.planDailyCompletions,
    required this.planDoneThisWeek,
    required this.planTotalThisWeek,
  });

  /// Total points earned from tasks completed this week.
  final int pointsThisWeek;

  /// Total tasks completed this week.
  final int tasksCompletedThisWeek;

  /// Daily-plan blocks completed per day over the last 7 days, oldest first.
  final List<DailyCompletion> planDailyCompletions;

  /// Daily-plan blocks done over the last 7 days.
  final int planDoneThisWeek;

  /// Daily-plan blocks scheduled over the last 7 days.
  final int planTotalThisWeek;

  /// Fraction of this week's plan blocks that are done (0 when none planned).
  double get planCompletionRate =>
      planTotalThisWeek == 0 ? 0 : planDoneThisWeek / planTotalThisWeek;

  /// An all-zero snapshot used while data loads.
  factory WeeklyStatistics.empty(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    return WeeklyStatistics(
      pointsThisWeek: 0,
      tasksCompletedThisWeek: 0,
      planDailyCompletions: List.generate(
        7,
        (i) => DailyCompletion(
          date: today.subtract(Duration(days: 6 - i)),
          count: 0,
        ),
      ),
      planDoneThisWeek: 0,
      planTotalThisWeek: 0,
    );
  }
}
