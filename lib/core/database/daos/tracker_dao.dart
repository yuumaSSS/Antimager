import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/tracker_table.dart';

part 'tracker_dao.g.dart';

/// Data-access object for progress trackers and their entry logs.
@DriftAccessor(tables: [Trackers, TrackerEntries])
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

  Future<void> insertTracker(TrackersCompanion tracker) =>
      into(trackers).insert(tracker);

  Future<bool> updateTracker(TrackerRow tracker) =>
      update(trackers).replace(tracker);

  /// Deletes a tracker and its entry log together (the `.references` cascade
  /// isn't emitted in this project's generated schema, so do it explicitly).
  Future<int> deleteTracker(String id) {
    return transaction(() async {
      await (delete(trackerEntries)..where((e) => e.trackerId.equals(id))).go();
      return (delete(trackers)..where((t) => t.id.equals(id))).go();
    });
  }

  Stream<List<TrackerEntryRow>> watchEntries(String trackerId) {
    return (select(trackerEntries)
          ..where((e) => e.trackerId.equals(trackerId))
          ..orderBy([(e) => OrderingTerm.desc(e.loggedAt)]))
        .watch();
  }

  /// Appends an entry and bumps the parent's running total + updatedAt in one
  /// transaction so the stored total can never drift from the log.
  Future<void> addEntry(TrackerEntriesCompanion entry, DateTime now) {
    return transaction(() async {
      await into(trackerEntries).insert(entry);
      final id = entry.trackerId.value;
      final row = await findById(id);
      if (row == null) return;
      await (update(trackers)..where((t) => t.id.equals(id))).write(
        TrackersCompanion(
          current: Value(row.current + entry.amount.value),
          updatedAt: Value(now),
        ),
      );
    });
  }

  /// Removes an entry and rolls its amount back out of the running total.
  Future<void> deleteEntry(String entryId, DateTime now) {
    return transaction(() async {
      final entry = await (select(trackerEntries)
            ..where((e) => e.id.equals(entryId)))
          .getSingleOrNull();
      if (entry == null) return;
      await (delete(trackerEntries)..where((e) => e.id.equals(entryId))).go();
      final row = await findById(entry.trackerId);
      if (row == null) return;
      await (update(trackers)..where((t) => t.id.equals(entry.trackerId)))
          .write(
        TrackersCompanion(
          current: Value(row.current - entry.amount),
          updatedAt: Value(now),
        ),
      );
    });
  }
}
