import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/achievement_unlock_table.dart';

part 'achievement_dao.g.dart';

/// Persists which achievements the user has unlocked (PRD §5 gamification
/// follow-up). The catalogue of possible achievements lives in the domain
/// layer; this only records earned ones.
@DriftAccessor(tables: [AchievementUnlocks])
class AchievementDao extends DatabaseAccessor<AppDatabase>
    with _$AchievementDaoMixin {
  AchievementDao(super.db);

  /// Watches every unlocked achievement, newest first.
  Stream<List<AchievementUnlockRow>> watchUnlocked() {
    return (select(achievementUnlocks)
          ..orderBy([(a) => OrderingTerm.desc(a.unlockedAt)]))
        .watch();
  }

  Future<List<AchievementUnlockRow>> getUnlocked() {
    return select(achievementUnlocks).get();
  }

  /// Records [id] as unlocked at [at] if it isn't already.
  Future<void> unlock(String id, DateTime at) {
    return into(achievementUnlocks).insert(
      AchievementUnlockRow(id: id, unlockedAt: at),
      mode: InsertMode.insertOrIgnore,
    );
  }
}
