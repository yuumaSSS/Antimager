import '../entities/user_stats.dart';

/// Pure, dependency-free streak math (PRD §6.8, reworked to the daily plan).
///
/// Streaks are measured in whole calendar days. A day counts when the daily
/// plan reaches the completion threshold; the streak resets when a
/// full calendar day passes without earning it. This class only does the date
/// math — deciding *whether* a day is earned lives in `SyncPlanStreak`.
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

  /// Reverts a same-day [registerCompletion] — used when the day drops back
  /// under the plan-completion threshold (e.g. an entry is un-ticked or a new
  /// one is added). No-op unless the streak was registered today.
  ///
  /// The date rolls back to yesterday so a later re-registration today counts
  /// as a normal next-day advance. [UserStats.longestStreak] is deliberately
  /// left alone: a bump can't be attributed to today with certainty, and being
  /// generous there is harmless.
  UserStats unregisterCompletion(UserStats stats, DateTime at) {
    final today = dateOnly(at);
    final last = stats.lastCompletionDate;
    if (last == null || _daysBetween(last, today) != 0) return stats;

    final reverted = stats.currentStreak > 0 ? stats.currentStreak - 1 : 0;
    return stats.copyWith(
      currentStreak: reverted,
      lastCompletionDate: () => today.subtract(const Duration(days: 1)),
    );
  }

  /// The effective current streak as observed at [now].
  ///
  /// A streak survives missed days up to the number of [UserStats.streakFreezes]
  /// owned (each freeze covers one missed day). Beyond that the streak is
  /// considered broken and reported as 0 even though the stored value has not
  /// yet been rewritten. This is a pure read — it does not consume freezes
  /// (that happens in [maintain]).
  int effectiveStreak(UserStats stats, DateTime now) {
    final last = stats.lastCompletionDate;
    if (last == null) return 0;
    final missed = _daysBetween(last, now) - 1;
    if (missed <= 0) return stats.currentStreak;
    return missed <= stats.streakFreezes ? stats.currentStreak : 0;
  }

  /// Applies passive day-over-day streak maintenance at [now], consuming streak
  /// freezes to cover missed days. Returns the same instance when nothing
  /// changed; otherwise the updated stats to persist.
  ///
  /// - 0 missed days → unchanged.
  /// - Missed days covered by freezes → consume that many freezes and treat the
  ///   streak as if completed yesterday (so it stays alive).
  /// - Missed days exceed freezes → streak resets to 0.
  UserStats maintain(UserStats stats, DateTime now) {
    final last = stats.lastCompletionDate;
    // A zero streak has nothing to protect — never burn freezes on it (the
    // date can be recent after an unregisterCompletion).
    if (last == null || stats.currentStreak == 0) return stats;
    final missed = _daysBetween(last, now) - 1;
    if (missed <= 0) return stats;

    if (missed <= stats.streakFreezes) {
      final yesterday = dateOnly(now).subtract(const Duration(days: 1));
      return stats.copyWith(
        streakFreezes: stats.streakFreezes - missed,
        lastCompletionDate: () => yesterday,
      );
    }
    return stats.copyWith(currentStreak: 0);
  }
}
