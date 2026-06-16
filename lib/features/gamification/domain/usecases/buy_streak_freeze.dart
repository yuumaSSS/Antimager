import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user_stats.dart';
import '../repositories/gamification_repository.dart';

/// Buys one streak freeze, spending [AppConstants.streakFreezeCost] points
/// (gamification follow-up). Fails if the user is already at the cap or can't
/// afford it.
class BuyStreakFreeze {
  BuyStreakFreeze(this._gamification);

  final GamificationRepository _gamification;

  Future<Result<UserStats>> call() async {
    final statsResult = await _gamification.getStats();
    if (statsResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final stats = (statsResult as Success<UserStats>).value;

    if (stats.streakFreezes >= AppConstants.maxStreakFreezes) {
      return const FailureResult(
        ValidationFailure('You already own the maximum number of freezes.'),
      );
    }
    if (stats.totalPoints < AppConstants.streakFreezeCost) {
      return const FailureResult(
        ValidationFailure('Not enough points for a streak freeze.'),
      );
    }

    await _gamification.deductPoints(AppConstants.streakFreezeCost);
    return _gamification.setStreakFreezes(stats.streakFreezes + 1);
  }
}
