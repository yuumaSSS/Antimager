import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../data/repositories/reward_repository_impl.dart';
import '../../domain/entities/reward.dart';
import '../../domain/entities/reward_redemption.dart';
import '../../domain/repositories/reward_repository.dart';
import '../../domain/usecases/redeem_reward.dart';

/// The reward repository, wired to the shared database.
final rewardRepositoryProvider = Provider<RewardRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return RewardRepositoryImpl(db.rewardDao);
});

/// Use case: redeem a reward, deducting points.
final redeemRewardProvider = Provider<RedeemReward>((ref) {
  return RedeemReward(
    rewardRepository: ref.watch(rewardRepositoryProvider),
    gamificationRepository: ref.watch(gamificationRepositoryProvider),
  );
});

/// All rewards, newest first.
final rewardsProvider = StreamProvider<List<Reward>>((ref) {
  return ref.watch(rewardRepositoryProvider).watchRewards();
});

/// Redemption history (capped at 50).
final redemptionHistoryProvider =
    StreamProvider<List<RewardRedemption>>((ref) {
  return ref.watch(rewardRepositoryProvider).watchRedemptions();
});

/// Rewards annotated with whether the user can currently afford each one,
/// combining [rewardsProvider] and the live point total.
final affordableRewardsProvider = Provider<Map<String, bool>>((ref) {
  final rewards = ref.watch(rewardsProvider).valueOrNull ?? const [];
  final total = ref.watch(totalPointsProvider);
  return {for (final r in rewards) r.id: r.isAffordableWith(total)};
});
