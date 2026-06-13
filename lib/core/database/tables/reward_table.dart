import 'package:drift/drift.dart';

/// User-defined custom rewards (PRD §6.3).
@DataClassName('RewardRow')
class Rewards extends Table {
  TextColumn get id => text()();

  TextColumn get name => text().withLength(min: 1, max: 200)();

  TextColumn get description => text().nullable()();

  /// Point cost (1..1000), validated in the domain layer.
  IntColumn get cost => integer()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Log of reward redemptions (PRD §6.3, capped at 50 entries).
///
/// Stores a snapshot of the reward name/cost so history survives deletion of
/// the original reward.
@DataClassName('RewardRedemptionRow')
class RewardRedemptions extends Table {
  TextColumn get id => text()();

  /// Original reward id, nullable because the reward may later be deleted.
  TextColumn get rewardId => text().nullable()();

  /// Snapshot of the reward name at redemption time.
  TextColumn get rewardName => text()();

  /// Points spent on this redemption.
  IntColumn get cost => integer()();

  DateTimeColumn get redeemedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
