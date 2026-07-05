import '../../../../core/constants/app_constants.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../../../gamification/domain/services/streak_calculator.dart';
import '../repositories/daily_plan_repository.dart';

/// Keeps the daily streak in sync with today's plan completion (PRD §6.8
/// rework): the streak day is earned once at least
/// [AppConstants.planStreakCompletion] of today's entries are done, and taken
/// back if the day drops under the threshold again (un-ticking, adding a new
/// block). Run after every mutation that can change today's ratio.
///
/// Best-effort by design — a streak bookkeeping failure must never fail the
/// plan mutation that triggered it.
class SyncPlanStreak {
  SyncPlanStreak({
    required DailyPlanRepository planRepository,
    required GamificationRepository gamificationRepository,
    required StreakCalculator streakCalculator,
  })  : _plans = planRepository,
        _gamification = gamificationRepository,
        _streaks = streakCalculator;

  final DailyPlanRepository _plans;
  final GamificationRepository _gamification;
  final StreakCalculator _streaks;

  Future<void> call({DateTime? now}) async {
    final at = now ?? DateTime.now();
    final today = StreakCalculator.dateOnly(at);

    final entries = (await _plans.entriesForDate(today)).valueOrNull;
    final stats = (await _gamification.getStats()).valueOrNull;
    if (entries == null || stats == null) return;

    final total = entries.length;
    final done = entries.where((e) => e.done).length;
    final earned =
        total > 0 && done / total >= AppConstants.planStreakCompletion;

    final updated = earned
        ? _streaks.registerCompletion(stats, at)
        : _streaks.unregisterCompletion(stats, at);
    if (updated.currentStreak == stats.currentStreak &&
        updated.longestStreak == stats.longestStreak &&
        updated.lastCompletionDate == stats.lastCompletionDate) {
      return;
    }

    await _gamification.updateStreak(
      currentStreak: updated.currentStreak,
      longestStreak: updated.longestStreak,
      lastCompletionDate: updated.lastCompletionDate!,
    );
  }
}
