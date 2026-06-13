import '../../../../core/constants/app_constants.dart';

/// A user-defined custom reward (PRD §6.3).
class Reward {
  const Reward({
    required this.id,
    required this.name,
    this.description,
    required this.cost,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String? description;

  /// Point cost to redeem (1..1000).
  final int cost;

  final DateTime createdAt;

  bool get hasValidCost =>
      cost >= AppConstants.minRewardCost && cost <= AppConstants.maxRewardCost;

  /// Whether the reward can be redeemed given [totalPoints].
  bool isAffordableWith(int totalPoints) => totalPoints >= cost;

  /// Points still needed to afford this reward (0 if already affordable).
  int shortfallFrom(int totalPoints) =>
      (cost - totalPoints).clamp(0, cost);

  Reward copyWith({
    String? name,
    String? Function()? description,
    int? cost,
  }) {
    return Reward(
      id: id,
      name: name ?? this.name,
      description: description != null ? description() : this.description,
      cost: cost ?? this.cost,
      createdAt: createdAt,
    );
  }
}
