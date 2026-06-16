import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/plan_entry_table.dart';

part 'daily_plan_dao.g.dart';

/// Data-access object for daily-plan entries.
@DriftAccessor(tables: [PlanEntries])
class DailyPlanDao extends DatabaseAccessor<AppDatabase>
    with _$DailyPlanDaoMixin {
  DailyPlanDao(super.db);

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Watches a day's entries ordered by start time (then creation order).
  Stream<List<PlanEntryRow>> watchForDate(DateTime date) {
    final day = _dayOnly(date);
    return (select(planEntries)
          ..where((e) => e.date.equals(day))
          ..orderBy([
            (e) => OrderingTerm.asc(e.startMinute),
            (e) => OrderingTerm.asc(e.createdAt),
          ]))
        .watch();
  }

  Future<List<PlanEntryRow>> getForDate(DateTime date) {
    final day = _dayOnly(date);
    return (select(planEntries)
          ..where((e) => e.date.equals(day))
          ..orderBy([(e) => OrderingTerm.asc(e.startMinute)]))
        .get();
  }

  Future<PlanEntryRow?> findById(String id) =>
      (select(planEntries)..where((e) => e.id.equals(id))).getSingleOrNull();

  Future<void> insertEntry(PlanEntriesCompanion entry) =>
      into(planEntries).insert(entry);

  Future<bool> updateEntry(PlanEntryRow entry) =>
      update(planEntries).replace(entry);

  Future<void> setDone(String id, bool done) {
    return (update(planEntries)..where((e) => e.id.equals(id)))
        .write(PlanEntriesCompanion(done: Value(done)));
  }

  Future<int> deleteEntry(String id) =>
      (delete(planEntries)..where((e) => e.id.equals(id))).go();
}
