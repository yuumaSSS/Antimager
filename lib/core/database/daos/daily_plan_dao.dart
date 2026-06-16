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

  /// Entries on or after [day] (date-only) — used to re-arm reminders on start.
  Future<List<PlanEntryRow>> getFrom(DateTime day) {
    final from = _dayOnly(day);
    return (select(planEntries)
          ..where((e) => e.date.isBiggerOrEqualValue(from)))
        .get();
  }

  /// Entries whose reminder hasn't fired yet and aren't done — the candidate set
  /// the background poller checks against the clock.
  Future<List<PlanEntryRow>> pendingReminderEntries() {
    return (select(planEntries)
          ..where((e) => e.done.equals(false) & e.reminderFired.equals(false)))
        .get();
  }

  Future<void> markReminderFired(String id) {
    return (update(planEntries)..where((e) => e.id.equals(id)))
        .write(const PlanEntriesCompanion(reminderFired: Value(true)));
  }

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
