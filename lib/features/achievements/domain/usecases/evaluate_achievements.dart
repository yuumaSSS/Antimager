import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../achievement_catalog.dart';
import '../entities/achievement.dart';
import '../repositories/achievement_repository.dart';

/// Evaluates the achievement catalogue against the user's current progress and
/// persists any newly unlocked ones (PRD §5 gamification follow-up).
///
/// Returns the achievements unlocked *by this call* (empty if none) so the UI
/// can celebrate them. Idempotent: already-unlocked achievements are skipped.
class EvaluateAchievements {
  EvaluateAchievements({
    required AchievementRepository achievementRepository,
    required GamificationRepository gamificationRepository,
    required TaskRepository taskRepository,
  })  : _achievements = achievementRepository,
        _gamification = gamificationRepository,
        _tasks = taskRepository;

  final AchievementRepository _achievements;
  final GamificationRepository _gamification;
  final TaskRepository _tasks;

  Future<List<AchievementDef>> call({DateTime? now}) async {
    final stats = (await _gamification.getStats()).valueOrNull;
    if (stats == null) return const [];
    final completed = (await _tasks.getCompletedHistory()).valueOrNull ?? const [];

    final progress = AchievementProgress(
      tasksCompleted: completed.length,
      totalPoints: stats.totalPoints,
      longestStreak: stats.longestStreak,
    );

    final already = await _achievements.unlockedIds();
    final at = now ?? DateTime.now();
    final newlyUnlocked = <AchievementDef>[];

    for (final def in AchievementCatalog.all) {
      if (already.contains(def.id)) continue;
      if (def.isMetBy(progress)) {
        await _achievements.unlock(def.id, at);
        newlyUnlocked.add(def);
      }
    }
    return newlyUnlocked;
  }
}
