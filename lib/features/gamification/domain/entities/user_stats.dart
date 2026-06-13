/// The user's cumulative gamification state (PRD §6.2, §6.8).
class UserStats {
  const UserStats({
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletionDate,
  });

  /// Cumulative total points; never negative.
  final int totalPoints;

  /// Current consecutive-day completion streak.
  final int currentStreak;

  /// Best streak ever achieved.
  final int longestStreak;

  /// Calendar date of the last day a task was completed (date-only meaning).
  final DateTime? lastCompletionDate;

  UserStats copyWith({
    int? totalPoints,
    int? currentStreak,
    int? longestStreak,
    DateTime? Function()? lastCompletionDate,
  }) {
    return UserStats(
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCompletionDate: lastCompletionDate != null
          ? lastCompletionDate()
          : this.lastCompletionDate,
    );
  }
}
