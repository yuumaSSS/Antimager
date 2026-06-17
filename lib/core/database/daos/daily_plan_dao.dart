import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/plan_entry_table.dart';
import '../tables/plan_template_table.dart';

part 'daily_plan_dao.g.dart';

/// Data-access object for daily-plan entries and recurring templates.
@DriftAccessor(tables: [PlanEntries, PlanTemplates])
class DailyPlanDao extends DatabaseAccessor<AppDatabase>
    with _$DailyPlanDaoMixin {
  DailyPlanDao(super.db);

  DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Watches a day's (non-skipped) entries ordered by start time, then creation.
  Stream<List<PlanEntryRow>> watchForDate(DateTime date) {
    final day = _dayOnly(date);
    return (select(planEntries)
          ..where((e) => e.date.equals(day) & e.skipped.equals(false))
          ..orderBy([
            (e) => OrderingTerm.asc(e.startMinute),
            (e) => OrderingTerm.asc(e.createdAt),
          ]))
        .watch();
  }

  Future<List<PlanEntryRow>> getForDate(DateTime date) {
    final day = _dayOnly(date);
    return (select(planEntries)
          ..where((e) => e.date.equals(day) & e.skipped.equals(false))
          ..orderBy([(e) => OrderingTerm.asc(e.startMinute)]))
        .get();
  }

  Future<PlanEntryRow?> findById(String id) =>
      (select(planEntries)..where((e) => e.id.equals(id))).getSingleOrNull();

  /// Entries on or after [day] (date-only) — used to re-arm reminders on start.
  Future<List<PlanEntryRow>> getFrom(DateTime day) {
    final from = _dayOnly(day);
    return (select(planEntries)
          ..where((e) =>
              e.date.isBiggerOrEqualValue(from) & e.skipped.equals(false)))
        .get();
  }

  /// Entries whose reminder hasn't fired yet, aren't done and aren't skipped —
  /// the candidate set the background poller checks against the clock.
  Future<List<PlanEntryRow>> pendingReminderEntries() {
    return (select(planEntries)
          ..where((e) =>
              e.done.equals(false) &
              e.reminderFired.equals(false) &
              e.skipped.equals(false)))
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

  /// Tombstones a single occurrence ("delete this day only") so it disappears
  /// from the UI but materialisation won't recreate it.
  Future<void> skipEntry(String id) {
    return (update(planEntries)..where((e) => e.id.equals(id)))
        .write(const PlanEntriesCompanion(skipped: Value(true)));
  }

  Future<int> deleteEntry(String id) =>
      (delete(planEntries)..where((e) => e.id.equals(id))).go();

  // ---- Recurring templates ----

  Future<void> insertTemplate(PlanTemplatesCompanion template) =>
      into(planTemplates).insert(template);

  Future<bool> updateTemplate(PlanTemplateRow template) =>
      update(planTemplates).replace(template);

  Future<PlanTemplateRow?> findTemplateById(String id) =>
      (select(planTemplates)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<PlanTemplateRow>> activeTemplates() =>
      (select(planTemplates)..where((t) => t.active.equals(true))).get();

  Stream<List<PlanTemplateRow>> watchTemplates() =>
      (select(planTemplates)
            ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
          .watch();

  Future<int> deleteTemplate(String id) =>
      (delete(planTemplates)..where((t) => t.id.equals(id))).go();

  /// Whether an entry already exists for [templateId] on [date] (date-only).
  /// Includes skipped tombstones so materialisation stays a no-op for them.
  Future<bool> hasEntryForTemplateOnDate(String templateId, DateTime date) async {
    final day = _dayOnly(date);
    final row = await (select(planEntries)
          ..where((e) => e.templateId.equals(templateId) & e.date.equals(day))
          ..limit(1))
        .getSingleOrNull();
    return row != null;
  }

  /// Future occurrences of a series that are still "pristine" (not done, not
  /// skipped) on or after [fromDay] — the rows a series edit/delete may discard
  /// so they re-materialise fresh, leaving past and completed days as history.
  Future<List<PlanEntryRow>> pristineFutureSeriesEntries(
    String templateId,
    DateTime fromDay,
  ) {
    final from = _dayOnly(fromDay);
    return (select(planEntries)
          ..where((e) =>
              e.templateId.equals(templateId) &
              e.date.isBiggerOrEqualValue(from) &
              e.done.equals(false) &
              e.skipped.equals(false)))
        .get();
  }

  /// Deletes the [pristineFutureSeriesEntries] of a series.
  Future<int> deletePristineFutureSeriesEntries(
    String templateId,
    DateTime fromDay,
  ) {
    final from = _dayOnly(fromDay);
    return (delete(planEntries)
          ..where((e) =>
              e.templateId.equals(templateId) &
              e.date.isBiggerOrEqualValue(from) &
              e.done.equals(false) &
              e.skipped.equals(false)))
        .go();
  }
}
