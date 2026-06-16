import '../../../../core/utils/result.dart';
import '../entities/plan_entry.dart';

/// Contract for daily-plan persistence and queries.
abstract interface class DailyPlanRepository {
  /// Streams a day's entries ordered by start time.
  Stream<List<PlanEntry>> watchEntriesForDate(DateTime date);

  /// One-shot read of a day's entries (used by the chatbot context).
  Future<Result<List<PlanEntry>>> entriesForDate(DateTime date);

  Future<Result<PlanEntry>> addEntry(PlanEntryDraft draft);

  Future<Result<PlanEntry>> updateEntry(PlanEntry entry);

  Future<Result<void>> setDone(String id, bool done);

  Future<Result<void>> deleteEntry(String id);

  Future<Result<PlanEntry>> getEntry(String id);
}
