import '../entities/user_stats.dart';

/// Pure, dependency-free streak math (PRD §6.8).
///
/// Streaks are measured in whole calendar days. A streak advances when at
/// least one task is completed on a new day, and resets when a full calendar
/// day passes with no completion.
class StreakCalculator {
  const StreakCalculator();

  /// Strips the time component, keeping only the calendar day.
  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  /// Whole-day difference between two calendar days (b - a).
  static int _daysBetween(DateTime a, DateTime b) {
    return dateOnly(b).difference(dateOnly(a)).inDays;
  }

  /// Returns updated stats after a task is completed at [completedAt].
  ///
  /// - First ever completion → streak 1.
  /// - Same day as last completion → unchanged (already counted).
  /// - Exactly the next day → streak + 1.
  /// - A gap of 2+ days → streak restarts at 1.
  UserStats registerCompletion(UserStats stats, DateTime completedAt) {
    final today = dateOnly(completedAt);
    final last = stats.lastCompletionDate;

    int newStreak;
    if (last == null) {
      newStreak = 1;
    } else {
      final gap = _daysBetween(last, today);
      newStreak = switch (gap) {
        <= 0 => stats.currentStreak == 0 ? 1 : stats.currentStreak,
        1 => stats.currentStreak + 1,
        _ => 1,
      };
    }

    final longest =
        newStreak > stats.longestStreak ? newStreak : stats.longestStreak;

    return stats.copyWith(
      currentStreak: newStreak,
      longestStreak: longest,
      lastCompletionDate: () => today,
    );
  }

  /// The effective current streak as observed at [now].
  ///
  /// If more than one full day has elapsed since the last completion, the
  /// streak is considered broken and reported as 0 even though the stored
  /// value has not yet been rewritten.
  int effectiveStreak(UserStats stats, DateTime now) {
    final last = stats.lastCompletionDate;
    if (last == null) return 0;
    final gap = _daysBetween(last, now);
    return gap <= 1 ? stats.currentStreak : 0;
  }
}
