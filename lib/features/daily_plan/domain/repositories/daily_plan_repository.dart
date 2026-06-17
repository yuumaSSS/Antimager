import '../../../../core/utils/result.dart';
import '../entities/plan_entry.dart';
import '../entities/plan_template.dart';

/// Contract for daily-plan persistence and queries.
abstract interface class DailyPlanRepository {
  /// Streams a day's entries ordered by start time.
  Stream<List<PlanEntry>> watchEntriesForDate(DateTime date);

  /// One-shot read of a day's entries (used by the chatbot context).
  Future<Result<List<PlanEntry>>> entriesForDate(DateTime date);

  /// Entries on or after [day] — used to re-arm reminders on app start.
  Future<Result<List<PlanEntry>>> upcomingEntries(DateTime day);

  Future<Result<PlanEntry>> addEntry(PlanEntryDraft draft);

  Future<Result<PlanEntry>> updateEntry(PlanEntry entry);

  Future<Result<void>> setDone(String id, bool done);

  Future<Result<void>> deleteEntry(String id);

  /// Tombstones one recurring occurrence ("delete this day only").
  Future<Result<void>> skipEntry(String id);

  Future<Result<PlanEntry>> getEntry(String id);

  // ---- Recurring templates ("habits") ----

  Future<Result<PlanTemplate>> addTemplate(PlanTemplateDraft draft);

  Future<Result<PlanTemplate>> updateTemplate(PlanTemplate template);

  Future<Result<PlanTemplate>> getTemplate(String id);

  /// All active recurring series — read-only context for the chatbot.
  Future<Result<List<PlanTemplate>>> activeTemplates();

  /// Deletes a series definition (does not touch its already-materialised rows;
  /// callers clear future rows first via [pristineFutureSeriesEntries]).
  Future<Result<void>> deleteTemplate(String id);

  /// Pristine (not done, not skipped) future occurrences of a series on or
  /// after [fromDay] — the rows a series edit/delete may discard.
  Future<Result<List<PlanEntry>>> pristineFutureSeriesEntries(
    String templateId,
    DateTime fromDay,
  );

  /// Discards the [pristineFutureSeriesEntries] of a series so they can be
  /// re-materialised (used by series edit) or dropped (series delete).
  Future<Result<void>> clearPristineFutureSeriesEntries(
    String templateId,
    DateTime fromDay,
  );

  /// Materialises every active template's occurrences across `[fromDay, toDay]`
  /// into real entry rows, skipping any `(template, day)` that already has a row.
  /// Returns just the rows it created, so the caller can arm their reminders.
  Future<Result<List<PlanEntry>>> materializeForRange(
    DateTime fromDay,
    DateTime toDay,
  );
}
