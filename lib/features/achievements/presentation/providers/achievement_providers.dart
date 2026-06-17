import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../data/repositories/achievement_repository_impl.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/repositories/achievement_repository.dart';
import '../../domain/usecases/evaluate_achievements.dart';

/// The achievement repository, wired to the shared database.
final achievementRepositoryProvider = Provider<AchievementRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return AchievementRepositoryImpl(db.achievementDao);
});

/// Use case that unlocks newly earned achievements and returns them.
final evaluateAchievementsProvider = Provider<EvaluateAchievements>((ref) {
  return EvaluateAchievements(
    achievementRepository: ref.watch(achievementRepositoryProvider),
    gamificationRepository: ref.watch(gamificationRepositoryProvider),
    taskRepository: ref.watch(taskRepositoryProvider),
  );
});

/// Live stream of unlocked achievements (newest first).
final unlockedAchievementsProvider =
    StreamProvider<List<UnlockedAchievement>>((ref) {
  return ref.watch(achievementRepositoryProvider).watchUnlocked();
});

/// The set of unlocked achievement ids (empty while loading).
final unlockedAchievementIdsProvider = Provider<Set<String>>((ref) {
  final list = ref.watch(unlockedAchievementsProvider).valueOrNull ?? const [];
  return list.map((a) => a.id).toSet();
});
