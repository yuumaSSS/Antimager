import '../../../../core/utils/result.dart';
import '../entities/tracker.dart';
import '../entities/tracker_entry.dart';

/// Contract for progress-tracker persistence and their entry logs.
abstract interface class TrackerRepository {
  /// Streams the user's trackers, most recently updated first.
  Stream<List<Tracker>> watchTrackers({bool archived = false});

  Future<Result<Tracker>> getTracker(String id);

  Future<Result<Tracker>> createTracker(TrackerDraft draft);

  Future<Result<Tracker>> updateTracker(Tracker tracker);

  Future<Result<void>> deleteTracker(String id);

  /// Streams a tracker's entry log, newest first.
  Stream<List<TrackerEntry>> watchEntries(String trackerId);

  /// Logs a progress step ([amount] may be negative) and returns the tracker
  /// with its updated running total.
  Future<Result<Tracker>> logProgress(
    String trackerId,
    double amount, {
    String? note,
  });

  /// Removes a logged entry and rolls its amount back out of the total.
  Future<Result<void>> deleteEntry(String entryId);
}
