import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/reward_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/reward.dart';
import '../../domain/entities/reward_redemption.dart';
import '../../domain/repositories/reward_repository.dart';

/// Drift-backed implementation of [RewardRepository].
class RewardRepositoryImpl implements RewardRepository {
  RewardRepositoryImpl(this._dao, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final RewardDao _dao;
  final Uuid _uuid;

  Reward _toDomain(RewardRow row) => Reward(
        id: row.id,
        name: row.name,
        description: row.description,
        cost: row.cost,
        createdAt: row.createdAt,
      );

  RewardRedemption _redemptionToDomain(RewardRedemptionRow row) =>
      RewardRedemption(
        id: row.id,
        rewardId: row.rewardId,
        rewardName: row.rewardName,
        cost: row.cost,
        redeemedAt: row.redeemedAt,
      );

  @override
  Stream<List<Reward>> watchRewards() {
    return _dao.watchAllRewards().map(
          (rows) => rows.map(_toDomain).toList(),
        );
  }

  @override
  Stream<List<RewardRedemption>> watchRedemptions() {
    return _dao.watchRedemptions().map(
          (rows) => rows.map(_redemptionToDomain).toList(),
        );
  }

  @override
  Future<Result<Reward>> getReward(String id) async {
    try {
      final row = await _dao.findById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(_toDomain(row));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Reward>> createReward(RewardDraft draft) async {
    if (draft.name.trim().isEmpty) {
      return const FailureResult(ValidationFailure('Name is required.'));
    }
    if (draft.cost < AppConstants.minRewardCost ||
        draft.cost > AppConstants.maxRewardCost) {
      return const FailureResult(
        ValidationFailure('Cost must be between 1 and 1000.'),
      );
    }
    try {
      final id = _uuid.v4();
      await _dao.insertReward(
        RewardsCompanion.insert(
          id: id,
          name: draft.name.trim(),
          description: Value(draft.description),
          cost: draft.cost,
          createdAt: DateTime.now(),
        ),
      );
      final row = await _dao.findById(id);
      return Success(_toDomain(row!));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Reward>> updateReward(Reward reward) async {
    if (!reward.hasValidCost) {
      return const FailureResult(
        ValidationFailure('Cost must be between 1 and 1000.'),
      );
    }
    try {
      final ok = await _dao.updateReward(
        RewardRow(
          id: reward.id,
          name: reward.name,
          description: reward.description,
          cost: reward.cost,
          createdAt: reward.createdAt,
        ),
      );
      if (!ok) return const FailureResult(NotFoundFailure());
      return Success(reward);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteReward(String id) async {
    try {
      final count = await _dao.deleteReward(id);
      if (count == 0) return const FailureResult(NotFoundFailure());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<RewardRedemption>> recordRedemption(Reward reward) async {
    try {
      final redemption = RewardRedemption(
        id: _uuid.v4(),
        rewardId: reward.id,
        rewardName: reward.name,
        cost: reward.cost,
        redeemedAt: DateTime.now(),
      );
      await _dao.insertRedemption(
        RewardRedemptionsCompanion.insert(
          id: redemption.id,
          rewardId: Value(redemption.rewardId),
          rewardName: redemption.rewardName,
          cost: redemption.cost,
          redeemedAt: redemption.redeemedAt,
        ),
      );
      await _dao.pruneRedemptions(AppConstants.maxRewardRedemptionHistory);
      return Success(redemption);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
