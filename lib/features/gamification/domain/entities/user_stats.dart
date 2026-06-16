/// The user's cumulative gamification state (PRD §6.2, §6.8).
class UserStats {
  const UserStats({
    this.totalPoints = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletionDate,
    this.streakFreezes = 0,
  });

  /// Cumulative total points; never negative.
  final int totalPoints;

  /// Current consecutive-day completion streak.
  final int currentStreak;

  /// Best streak ever achieved.
  final int longestStreak;

  /// Calendar date of the last day a task was completed (date-only meaning).
  final DateTime? lastCompletionDate;

  /// Number of streak freezes owned (each covers one missed day).
  final int streakFreezes;

  UserStats copyWith({
    int? totalPoints,
    int? currentStreak,
    int? longestStreak,
    DateTime? Function()? lastCompletionDate,
    int? streakFreezes,
  }) {
    return UserStats(
      totalPoints: totalPoints ?? this.totalPoints,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastCompletionDate: lastCompletionDate != null
          ? lastCompletionDate()
          : this.lastCompletionDate,
      streakFreezes: streakFreezes ?? this.streakFreezes,
    );
  }
}
