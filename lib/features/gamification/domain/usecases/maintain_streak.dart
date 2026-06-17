import '../repositories/gamification_repository.dart';
import '../services/streak_calculator.dart';

/// Applies passive streak maintenance at app start (gamification follow-up):
/// consumes streak freezes to cover any missed days, or resets a broken streak.
///
/// Runs once on launch (after the overdue sweep). Idempotent — re-running on the
/// same day is a no-op.
class MaintainStreak {
  MaintainStreak({
    required GamificationRepository gamificationRepository,
    required StreakCalculator streakCalculator,
  })  : _gamification = gamificationRepository,
        _streaks = streakCalculator;

  final GamificationRepository _gamification;
  final StreakCalculator _streaks;

  Future<void> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final stats = (await _gamification.getStats()).valueOrNull;
    if (stats == null) return;

    final maintained = _streaks.maintain(stats, at);
    if (identical(maintained, stats)) return; // nothing changed

    await _gamification.setStreakFreezes(maintained.streakFreezes);
    await _gamification.updateStreak(
      currentStreak: maintained.currentStreak,
      longestStreak: maintained.longestStreak,
      lastCompletionDate:
          maintained.lastCompletionDate ?? stats.lastCompletionDate!,
    );
  }
}
