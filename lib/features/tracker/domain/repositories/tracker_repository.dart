import '../../../../core/utils/result.dart';
import '../entities/tracker.dart';
import '../entities/tracker_item.dart';

/// Contract for progress-tracker persistence and their checklist items.
abstract interface class TrackerRepository {
  /// Streams the user's trackers, most recently updated first.
  Stream<List<Tracker>> watchTrackers({bool archived = false});

  Future<Result<Tracker>> getTracker(String id);

  Future<Result<Tracker>> createTracker(TrackerDraft draft);

  Future<Result<Tracker>> updateTracker(Tracker tracker);

  Future<Result<void>> deleteTracker(String id);

  /// Streams a tracker's checklist items, in order.
  Stream<List<TrackerItem>> watchItems(String trackerId);

  /// Appends a checklist item and returns the tracker with refreshed counts.
  Future<Result<Tracker>> addItem(String trackerId, String title);

  /// Ticks an item on or off.
  Future<Result<void>> setItemDone(String itemId, bool done);

  /// Removes a checklist item.
  Future<Result<void>> deleteItem(String itemId);
}
