import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/user_stats_table.dart';

part 'user_stats_dao.g.dart';

/// Data-access object for the singleton user-stats row.
@DriftAccessor(tables: [UserStats])
class UserStatsDao extends DatabaseAccessor<AppDatabase>
    with _$UserStatsDaoMixin {
  UserStatsDao(super.db);

  static const int _rowId = 1;

  /// Returns the singleton stats row, creating it on first access.
  Future<UserStatsRow> getStats() async {
    final existing = await (select(userStats)
          ..where((s) => s.id.equals(_rowId)))
        .getSingleOrNull();
    if (existing != null) return existing;

    await into(userStats).insert(
      const UserStatsCompanion(id: Value(_rowId)),
      mode: InsertMode.insertOrIgnore,
    );
    return (select(userStats)..where((s) => s.id.equals(_rowId))).getSingle();
  }

  /// Watches the singleton stats row, emitting defaults if it has not been
  /// created yet (avoids a `watchSingle` error before first write).
  Stream<UserStatsRow> watchStats() {
    return (select(userStats)..where((s) => s.id.equals(_rowId)))
        .watch()
        .map((rows) => rows.isEmpty ? _defaults : rows.first);
  }

  static final _defaults = UserStatsRow(
    id: _rowId,
    totalPoints: 0,
    currentStreak: 0,
    longestStreak: 0,
    streakFreezes: 0,
  );

  Future<void> updateStats(UserStatsCompanion changes) async {
    await getStats(); // ensure the row exists
    await (update(userStats)..where((s) => s.id.equals(_rowId)))
        .write(changes);
  }
}
