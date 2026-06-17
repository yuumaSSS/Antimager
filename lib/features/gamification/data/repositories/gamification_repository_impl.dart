import 'package:drift/drift.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/user_stats_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_stats.dart';
import '../../domain/repositories/gamification_repository.dart';

/// Drift-backed implementation of [GamificationRepository].
class GamificationRepositoryImpl implements GamificationRepository {
  GamificationRepositoryImpl(this._dao);

  final UserStatsDao _dao;

  UserStats _toDomain(dynamic row) => UserStats(
        totalPoints: row.totalPoints as int,
        currentStreak: row.currentStreak as int,
        longestStreak: row.longestStreak as int,
        lastCompletionDate: row.lastCompletionDate as DateTime?,
        streakFreezes: row.streakFreezes as int,
      );

  @override
  Stream<UserStats> watchStats() => _dao.watchStats().map(_toDomain);

  @override
  Future<Result<UserStats>> getStats() async {
    try {
      final row = await _dao.getStats();
      return Success(_toDomain(row));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserStats>> addPoints(int amount) async {
    try {
      final current = await _dao.getStats();
      final newTotal = current.totalPoints + amount;
      await _dao.updateStats(UserStatsCompanion(totalPoints: Value(newTotal)));
      return getStats();
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserStats>> deductPoints(int amount) async {
    try {
      final current = await _dao.getStats();
      // Points can never go below the floor (PRD §6.2).
      final newTotal =
          (current.totalPoints - amount).clamp(AppConstants.minTotalPoints, 1 << 31);
      await _dao.updateStats(UserStatsCompanion(totalPoints: Value(newTotal)));
      return getStats();
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserStats>> updateStreak({
    required int currentStreak,
    required int longestStreak,
    required DateTime lastCompletionDate,
  }) async {
    try {
      await _dao.updateStats(
        UserStatsCompanion(
          currentStreak: Value(currentStreak),
          longestStreak: Value(longestStreak),
          lastCompletionDate: Value(lastCompletionDate),
        ),
      );
      return getStats();
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<UserStats>> setStreakFreezes(int count) async {
    try {
      await _dao.updateStats(
        UserStatsCompanion(streakFreezes: Value(count < 0 ? 0 : count)),
      );
      return getStats();
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
