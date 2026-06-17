import '../entities/achievement.dart';

/// Contract for persisting which achievements the user has unlocked.
abstract interface class AchievementRepository {
  /// Streams unlocked achievements, newest first.
  Stream<List<UnlockedAchievement>> watchUnlocked();

  /// The set of unlocked achievement ids.
  Future<Set<String>> unlockedIds();

  /// Records [id] as unlocked at [at] (no-op if already unlocked).
  Future<void> unlock(String id, DateTime at);
}
