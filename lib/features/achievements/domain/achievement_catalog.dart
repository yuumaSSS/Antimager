import 'entities/achievement.dart';

/// The fixed catalogue of achievements (PRD §5 gamification follow-up).
///
/// Ids are stable and persisted in `AchievementUnlocks`; never rename one
/// without a migration. Display strings live in the ARB files keyed by id.
class AchievementCatalog {
  AchievementCatalog._();

  static const List<AchievementDef> all = [
    AchievementDef(
      id: 'first_task',
      metric: AchievementMetric.tasksCompleted,
      threshold: 1,
    ),
    AchievementDef(
      id: 'ten_tasks',
      metric: AchievementMetric.tasksCompleted,
      threshold: 10,
    ),
    AchievementDef(
      id: 'fifty_tasks',
      metric: AchievementMetric.tasksCompleted,
      threshold: 50,
    ),
    AchievementDef(
      id: 'hundred_tasks',
      metric: AchievementMetric.tasksCompleted,
      threshold: 100,
    ),
    AchievementDef(
      id: 'streak_3',
      metric: AchievementMetric.streak,
      threshold: 3,
    ),
    AchievementDef(
      id: 'streak_7',
      metric: AchievementMetric.streak,
      threshold: 7,
    ),
    AchievementDef(
      id: 'streak_30',
      metric: AchievementMetric.streak,
      threshold: 30,
    ),
    AchievementDef(
      id: 'points_500',
      metric: AchievementMetric.totalPoints,
      threshold: 500,
    ),
    AchievementDef(
      id: 'points_1000',
      metric: AchievementMetric.totalPoints,
      threshold: 1000,
    ),
  ];

  static AchievementDef? byId(String id) {
    for (final a in all) {
      if (a.id == id) return a;
    }
    return null;
  }
}
