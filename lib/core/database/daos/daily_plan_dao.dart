import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/plan_entry_table.dart';
import '../tables/plan_occurrence_override_table.dart';
import '../tables/plan_series_table.dart';

part 'daily_plan_dao.g.dart';

/// Data-access object for daily-plan entries, recurring series and their
/// per-occurrence overrides.
@DriftAccessor(tables: [PlanEntries, PlanSeries, PlanOccurrenceOverrides])
class DailyPlanDao extends DatabaseAccessor<AppDatabase>
    with _$DailyPlanDaoMixin {
  DailyPlanDao(super.db);

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  // ---- One-off entries ----

  /// Watches a day's entries ordered by start time, then creation.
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
          ..where((e) =>
              e.done.equals(false) & e.reminderFired.equals(false)))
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

  // ---- Recurring series ----

  Stream<List<PlanSeriesRow>> watchActiveSeries() =>
      (select(planSeries)
            ..where((s) => s.active.equals(true))
            ..orderBy([(s) => OrderingTerm.asc(s.startMinute)]))
          .watch();

  Future<List<PlanSeriesRow>> activeSeries() =>
      (select(planSeries)..where((s) => s.active.equals(true))).get();

  Future<PlanSeriesRow?> findSeriesById(String id) =>
      (select(planSeries)..where((s) => s.id.equals(id))).getSingleOrNull();

  Future<void> insertSeries(PlanSeriesCompanion series) =>
      into(planSeries).insert(series);

  Future<bool> updateSeries(PlanSeriesRow series) =>
      update(planSeries).replace(series);

  /// Deletes a series together with all of its per-occurrence overrides,
  /// atomically. Returns the number of series rows removed (0 or 1).
  Future<int> deleteSeries(String id) {
    return transaction(() async {
      await (delete(planOccurrenceOverrides)..where((o) => o.seriesId.equals(id)))
          .go();
      return (delete(planSeries)..where((s) => s.id.equals(id))).go();
    });
  }

  // ---- Per-occurrence overrides ----

  Stream<List<PlanOccurrenceOverrideRow>> watchOverridesForDate(DateTime date) {
    final day = _dayOnly(date);
    return (select(planOccurrenceOverrides)
          ..where((o) => o.originalDate.equals(day)))
        .watch();
  }

  Future<List<PlanOccurrenceOverrideRow>> overridesForDate(DateTime date) {
    final day = _dayOnly(date);
    return (select(planOccurrenceOverrides)
          ..where((o) => o.originalDate.equals(day)))
        .get();
  }

  Future<PlanOccurrenceOverrideRow?> findOverride(
    String seriesId,
    DateTime date,
  ) {
    final day = _dayOnly(date);
    return (select(planOccurrenceOverrides)
          ..where((o) => o.seriesId.equals(seriesId) &
              o.originalDate.equals(day)))
        .getSingleOrNull();
  }

  Future<void> insertOverride(PlanOccurrenceOverridesCompanion override) =>
      into(planOccurrenceOverrides).insert(override);

  /// Removes a series' overrides on or after [fromDate] (date-only) — used when
  /// a series is truncated or split so stale future exceptions don't linger.
  Future<int> clearOverridesFrom(String seriesId, DateTime fromDate) {
    final from = _dayOnly(fromDate);
    return (delete(planOccurrenceOverrides)
          ..where((o) =>
              o.seriesId.equals(seriesId) &
              o.originalDate.isBiggerOrEqualValue(from)))
        .go();
  }

  Future<void> writeOverride(
    String id,
    PlanOccurrenceOverridesCompanion changes,
  ) {
    return (update(planOccurrenceOverrides)..where((o) => o.id.equals(id)))
        .write(changes);
  }
}
