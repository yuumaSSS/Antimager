/// The user metric an achievement is measured against.
enum AchievementMetric {
  /// Number of tasks completed (lifetime, up to the history cap).
  tasksCompleted,

  /// Cumulative total points.
  totalPoints,

  /// Best streak reached.
  streak,
}

/// A snapshot of the values achievements are evaluated against.
class AchievementProgress {
  const AchievementProgress({
    required this.tasksCompleted,
    required this.totalPoints,
    required this.longestStreak,
  });

  final int tasksCompleted;
  final int totalPoints;
  final int longestStreak;

  int valueFor(AchievementMetric metric) => switch (metric) {
        AchievementMetric.tasksCompleted => tasksCompleted,
        AchievementMetric.totalPoints => totalPoints,
        AchievementMetric.streak => longestStreak,
      };
}

/// A definition in the achievement catalogue (PRD §5 gamification follow-up).
///
/// The display name/description are resolved per-locale in the presentation
/// layer keyed by [id]; the domain only carries the unlock rule.
class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.metric,
    required this.threshold,
  });

  final String id;
  final AchievementMetric metric;
  final int threshold;

  /// Whether [progress] satisfies this achievement's unlock rule.
  bool isMetBy(AchievementProgress progress) =>
      progress.valueFor(metric) >= threshold;
}

/// An achievement the user has unlocked, with when it happened.
class UnlockedAchievement {
  const UnlockedAchievement({required this.id, required this.unlockedAt});

  final String id;
  final DateTime unlockedAt;
}
