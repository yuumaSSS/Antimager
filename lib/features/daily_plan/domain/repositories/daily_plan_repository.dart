import '../../../../core/utils/result.dart';
import '../entities/plan_entry.dart';
import '../entities/plan_series.dart';

/// Contract for daily-plan persistence and queries.
///
/// A day's entries are the union of one-off [PlanEntry]s stored directly and
/// the occurrences of recurring [PlanSeries] computed on read. Recurring
/// occurrences carry a synthetic `OccurrenceRef` id and a non-null
/// [PlanEntry.seriesId]; the id-based mutations below ([setDone], [updateEntry],
/// [deleteEntry], [getEntry]) detect that and act on the occurrence's override
/// rather than a real row.
abstract interface class DailyPlanRepository {
  /// Streams a day's entries (one-off + recurring occurrences), ordered by
  /// start time.
  Stream<List<PlanEntry>> watchEntriesForDate(DateTime date);

  /// One-shot read of a day's entries (used by the chatbot context).
  Future<Result<List<PlanEntry>>> entriesForDate(DateTime date);

  /// One-off entries on or after [day] — used to re-arm reminders on app start.
  Future<Result<List<PlanEntry>>> upcomingEntries(DateTime day);

  Future<Result<PlanEntry>> addEntry(PlanEntryDraft draft);

  /// Updates a one-off entry, or — for a recurring occurrence id — writes a
  /// single-day content override.
  Future<Result<PlanEntry>> updateEntry(PlanEntry entry);

  /// Marks an entry done. For a recurring occurrence id this stores the done
  /// state on that occurrence's override.
  Future<Result<void>> setDone(String id, bool done);

  /// Deletes a one-off entry, or — for a recurring occurrence id — cancels just
  /// that occurrence ("delete this day only"); the series continues.
  Future<Result<void>> deleteEntry(String id);

  Future<Result<PlanEntry>> getEntry(String id);

  // ---- Recurring series ----

  /// Streams the active recurring series (for the chatbot context / UI).
  Stream<List<PlanSeries>> watchActiveSeries();

  /// One-shot read of the active recurring series.
  Future<Result<List<PlanSeries>>> activeSeries();

  Future<Result<PlanSeries>> getSeries(String id);

  Future<Result<PlanSeries>> addSeries(PlanSeriesDraft draft);

  Future<Result<PlanSeries>> updateSeries(PlanSeries series);

  /// Deletes a series and all its per-occurrence overrides (cascade).
  Future<Result<void>> deleteSeries(String id);

  /// Ends a series on [lastDay] ("delete this and following"): sets the rule's
  /// `until` to [lastDay] and clears any overrides after it. Deletes the series
  /// outright if [lastDay] falls before its start.
  Future<Result<void>> endSeries(String seriesId, DateTime lastDay);

  /// Splits a series at [fromDate] ("edit this and following"): truncates
  /// [original] to end the day before [fromDate], clears its overrides from
  /// [fromDate] on, and creates a new series ([newPart]) starting on [fromDate].
  /// If [fromDate] is on or before the original start, the whole series is
  /// updated in place instead. Returns the series that now covers [fromDate].
  Future<Result<PlanSeries>> splitSeries({
    required PlanSeries original,
    required DateTime fromDate,
    required PlanSeriesDraft newPart,
  });

  // ---- Recurring reminders (delivered by the background poller) ----

  /// Recurring occurrences whose "10 minutes before" reminder is due at [now]
  /// (within the catch-up grace), excluding cancelled, done, or already-fired
  /// ones. Computed from the active series — there are no pre-scheduled rows.
  Future<Result<List<PlanEntry>>> dueRecurringReminders(DateTime now);

  /// Marks a recurring occurrence's reminder as fired (so it shows once), given
  /// its synthetic occurrence id.
  Future<Result<void>> markRecurringReminderFired(String occurrenceId);
}
