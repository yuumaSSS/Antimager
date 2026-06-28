import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tracker_table.dart';

part 'tracker_dao.g.dart';

/// Data-access object for progress trackers and their checklist items.
@DriftAccessor(tables: [Trackers, TrackerItems])
class TrackerDao extends DatabaseAccessor<AppDatabase> with _$TrackerDaoMixin {
  TrackerDao(super.db);

  Stream<List<TrackerRow>> watchTrackers({bool archived = false}) {
    return (select(trackers)
          ..where((t) => t.archived.equals(archived))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  Future<TrackerRow?> findById(String id) {
    return (select(trackers)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  /// Inserts a tracker and its initial checklist [items] in one transaction,
  /// seeding the denormalised counts.
  Future<void> createTracker(
    TrackersCompanion tracker,
    List<TrackerItemsCompanion> items,
  ) {
    return transaction(() async {
      await into(trackers).insert(tracker);
      for (final item in items) {
        await into(trackerItems).insert(item);
      }
      await _recount(tracker.id.value, tracker.updatedAt.value);
    });
  }

  Future<bool> updateTracker(TrackerRow tracker) =>
      update(trackers).replace(tracker);

  /// Deletes a tracker and its items together (the `.references` cascade isn't
  /// emitted in this project's generated schema, so do it explicitly).
  Future<int> deleteTracker(String id) {
    return transaction(() async {
      await (delete(trackerItems)..where((i) => i.trackerId.equals(id))).go();
      return (delete(trackers)..where((t) => t.id.equals(id))).go();
    });
  }

  Stream<List<TrackerItemRow>> watchItems(String trackerId) {
    return (select(trackerItems)
          ..where((i) => i.trackerId.equals(trackerId))
          ..orderBy([
            (i) => OrderingTerm.asc(i.sortOrder),
            (i) => OrderingTerm.asc(i.createdAt),
          ]))
        .watch();
  }

  Future<void> addItem(TrackerItemsCompanion item, DateTime now) {
    return transaction(() async {
      await into(trackerItems).insert(item);
      await _recount(item.trackerId.value, now);
    });
  }

  Future<void> setItemDone(String itemId, bool done, DateTime now) {
    return transaction(() async {
      final item = await (select(trackerItems)
            ..where((i) => i.id.equals(itemId)))
          .getSingleOrNull();
      if (item == null) return;
      await (update(trackerItems)..where((i) => i.id.equals(itemId)))
          .write(TrackerItemsCompanion(done: Value(done)));
      await _recount(item.trackerId, now);
    });
  }

  Future<void> deleteItem(String itemId, DateTime now) {
    return transaction(() async {
      final item = await (select(trackerItems)
            ..where((i) => i.id.equals(itemId)))
          .getSingleOrNull();
      if (item == null) return;
      await (delete(trackerItems)..where((i) => i.id.equals(itemId))).go();
      await _recount(item.trackerId, now);
    });
  }

  /// Recomputes a tracker's done/total counts from its items and stamps
  /// updatedAt, so the stored counts can never drift from the checklist.
  Future<void> _recount(String trackerId, DateTime now) async {
    final items = await (select(trackerItems)
          ..where((i) => i.trackerId.equals(trackerId)))
        .get();
    final done = items.where((i) => i.done).length;
    await (update(trackers)..where((t) => t.id.equals(trackerId))).write(
      TrackersCompanion(
        doneCount: Value(done),
        totalCount: Value(items.length),
        updatedAt: Value(now),
      ),
    );
  }
}
