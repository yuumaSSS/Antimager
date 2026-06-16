import '../../../../core/utils/result.dart';
import '../entities/user_stats.dart';

/// Contract for the user's points and streak state (PRD §6.2, §6.8).
abstract interface class GamificationRepository {
  /// Streams the singleton user-stats record.
  Stream<UserStats> watchStats();

  /// Reads the current stats.
  Future<Result<UserStats>> getStats();

  /// Adds [amount] points to the total (used on task completion).
  /// Returns the updated stats.
  Future<Result<UserStats>> addPoints(int amount);

  /// Subtracts [amount] points, flooring the total at 0 (PRD §6.2).
  /// Used by penalties and reward redemptions.
  Future<Result<UserStats>> deductPoints(int amount);

  /// Persists a recalculated streak after a completion (PRD §6.8).
  Future<Result<UserStats>> updateStreak({
    required int currentStreak,
    required int longestStreak,
    required DateTime lastCompletionDate,
  });

  /// Sets the number of streak freezes owned (gamification follow-up).
  Future<Result<UserStats>> setStreakFreezes(int count);
}
