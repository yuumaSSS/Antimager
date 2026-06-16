import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/gamification_repository_impl.dart';
import '../../domain/entities/user_stats.dart';
import '../../domain/repositories/gamification_repository.dart';
import '../../domain/services/level_service.dart';
import '../../domain/services/streak_calculator.dart';
import '../../domain/usecases/buy_streak_freeze.dart';
import '../../domain/usecases/maintain_streak.dart';

/// Pure streak math, exposed for reuse and testing.
final streakCalculatorProvider =
    Provider<StreakCalculator>((ref) => const StreakCalculator());

/// The gamification repository, wired to the shared database.
final gamificationRepositoryProvider =
    Provider<GamificationRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return GamificationRepositoryImpl(db.userStatsDao);
});

/// Live stream of the user's points/streak stats.
final userStatsProvider = StreamProvider<UserStats>((ref) {
  return ref.watch(gamificationRepositoryProvider).watchStats();
});

/// The effective current streak as of now (0 if broken), derived from
/// [userStatsProvider] and the [clockProvider].
final effectiveStreakProvider = Provider<int>((ref) {
  final stats = ref.watch(userStatsProvider).valueOrNull;
  if (stats == null) return 0;
  final now = ref.watch(clockProvider)();
  return ref.watch(streakCalculatorProvider).effectiveStreak(stats, now);
});

/// Convenience: the current total points (0 while loading).
final totalPointsProvider = Provider<int>((ref) {
  return ref.watch(userStatsProvider).valueOrNull?.totalPoints ?? 0;
});

/// Pure level math, exposed for reuse and testing.
final levelServiceProvider =
    Provider<LevelService>((ref) => const LevelService());

/// The user's current level progression, derived from total points.
final levelProvider = Provider<LevelInfo>((ref) {
  final points = ref.watch(totalPointsProvider);
  return ref.watch(levelServiceProvider).levelFor(points);
});

/// Number of streak freezes the user currently owns (0 while loading).
final streakFreezesProvider = Provider<int>((ref) {
  return ref.watch(userStatsProvider).valueOrNull?.streakFreezes ?? 0;
});

/// Buys a streak freeze, spending points.
final buyStreakFreezeProvider = Provider<BuyStreakFreeze>((ref) {
  return BuyStreakFreeze(ref.watch(gamificationRepositoryProvider));
});

/// Passive streak maintenance (consumes freezes / resets), run at app start.
final maintainStreakProvider = Provider<MaintainStreak>((ref) {
  return MaintainStreak(
    gamificationRepository: ref.watch(gamificationRepositoryProvider),
    streakCalculator: ref.watch(streakCalculatorProvider),
  );
});
