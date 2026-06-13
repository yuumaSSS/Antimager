import '../../../../core/utils/result.dart';
import '../entities/reward.dart';
import '../entities/reward_redemption.dart';

/// Contract for reward persistence and redemption history (PRD §6.3).
abstract interface class RewardRepository {
  /// Streams all rewards, newest first.
  Stream<List<Reward>> watchRewards();

  /// Streams the redemption history (capped at 50, newest first).
  Stream<List<RewardRedemption>> watchRedemptions();

  Future<Result<Reward>> getReward(String id);

  Future<Result<Reward>> createReward(RewardDraft draft);

  Future<Result<Reward>> updateReward(Reward reward);

  Future<Result<void>> deleteReward(String id);

  /// Appends a redemption record and prunes history to its cap (PRD §6.3).
  /// Does not touch the user's point balance — that is the use case's job.
  Future<Result<RewardRedemption>> recordRedemption(Reward reward);
}
