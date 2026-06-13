import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/reward_table.dart';

part 'reward_dao.g.dart';

/// Data-access object for rewards and their redemption history.
@DriftAccessor(tables: [Rewards, RewardRedemptions])
class RewardDao extends DatabaseAccessor<AppDatabase> with _$RewardDaoMixin {
  RewardDao(super.db);

  Stream<List<RewardRow>> watchAllRewards() {
    return (select(rewards)
          ..orderBy([(r) => OrderingTerm.desc(r.createdAt)]))
        .watch();
  }

  Future<RewardRow?> findById(String id) {
    return (select(rewards)..where((r) => r.id.equals(id))).getSingleOrNull();
  }

  Future<void> insertReward(RewardsCompanion reward) =>
      into(rewards).insert(reward);

  Future<bool> updateReward(RewardRow reward) =>
      update(rewards).replace(reward);

  Future<int> deleteReward(String id) {
    return (delete(rewards)..where((r) => r.id.equals(id))).go();
  }

  // ---- Redemption history ----

  Stream<List<RewardRedemptionRow>> watchRedemptions() {
    return (select(rewardRedemptions)
          ..orderBy([(r) => OrderingTerm.desc(r.redeemedAt)]))
        .watch();
  }

  Future<void> insertRedemption(RewardRedemptionsCompanion redemption) =>
      into(rewardRedemptions).insert(redemption);

  /// Deletes redemptions beyond the most recent [keep] (PRD §6.3 cap of 50).
  Future<void> pruneRedemptions(int keep) async {
    final all = await (select(rewardRedemptions)
          ..orderBy([(r) => OrderingTerm.desc(r.redeemedAt)]))
        .get();
    if (all.length <= keep) return;
    final toDelete = all.skip(keep).map((r) => r.id).toList();
    await (delete(rewardRedemptions)..where((r) => r.id.isIn(toDelete))).go();
  }
}
