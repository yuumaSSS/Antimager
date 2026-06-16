import '../../../../core/database/daos/achievement_dao.dart';
import '../../domain/entities/achievement.dart';
import '../../domain/repositories/achievement_repository.dart';

/// Drift-backed implementation of [AchievementRepository].
class AchievementRepositoryImpl implements AchievementRepository {
  AchievementRepositoryImpl(this._dao);

  final AchievementDao _dao;

  @override
  Stream<List<UnlockedAchievement>> watchUnlocked() {
    return _dao.watchUnlocked().map(
          (rows) => rows
              .map((r) => UnlockedAchievement(id: r.id, unlockedAt: r.unlockedAt))
              .toList(),
        );
  }

  @override
  Future<Set<String>> unlockedIds() async {
    final rows = await _dao.getUnlocked();
    return rows.map((r) => r.id).toSet();
  }

  @override
  Future<void> unlock(String id, DateTime at) => _dao.unlock(id, at);
}
