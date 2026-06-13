/// A historical record of a redeemed reward (PRD §6.3).
///
/// Stores a snapshot of the reward name and cost so the entry remains
/// meaningful even after the original reward is deleted.
class RewardRedemption {
  const RewardRedemption({
    required this.id,
    this.rewardId,
    required this.rewardName,
    required this.cost,
    required this.redeemedAt,
  });

  final String id;

  /// Original reward id; null if the reward was later deleted.
  final String? rewardId;

  final String rewardName;
  final int cost;
  final DateTime redeemedAt;
}

/// Input payload for creating a reward.
class RewardDraft {
  const RewardDraft({
    required this.name,
    this.description,
    required this.cost,
  });

  final String name;
  final String? description;
  final int cost;
}
