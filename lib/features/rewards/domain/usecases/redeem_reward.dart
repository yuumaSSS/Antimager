import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../gamification/domain/repositories/gamification_repository.dart';
import '../entities/reward.dart';
import '../entities/reward_redemption.dart';
import '../repositories/reward_repository.dart';

/// Redeems a reward, deducting its cost from the user's points (PRD §6.3).
///
/// Guards against redeeming when the balance is insufficient and records the
/// redemption in history (which the repository keeps capped at 50).
class RedeemReward {
  RedeemReward({
    required RewardRepository rewardRepository,
    required GamificationRepository gamificationRepository,
  })  : _rewards = rewardRepository,
        _gamification = gamificationRepository;

  final RewardRepository _rewards;
  final GamificationRepository _gamification;

  Future<Result<RewardRedemption>> call(String rewardId) async {
    final rewardResult = await _rewards.getReward(rewardId);
    if (rewardResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final reward = (rewardResult as Success<Reward>).value;

    final statsResult = await _gamification.getStats();
    if (statsResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final totalPoints = (statsResult as Success).value.totalPoints as int;

    if (!reward.isAffordableWith(totalPoints)) {
      return FailureResult(
        InsufficientPointsFailure(reward.shortfallFrom(totalPoints)),
      );
    }

    // Deduct first, then record. Deduction is floored at 0 by the repository,
    // but the affordability check above guarantees a clean subtraction.
    await _gamification.deductPoints(reward.cost);
    return _rewards.recordRedemption(reward);
  }
}
