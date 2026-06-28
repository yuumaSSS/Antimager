import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/tracker_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/tracker.dart';
import '../../domain/entities/tracker_category.dart';
import '../../domain/entities/tracker_item.dart';
import '../../domain/repositories/tracker_repository.dart';

/// Drift-backed implementation of [TrackerRepository].
class TrackerRepositoryImpl implements TrackerRepository {
  TrackerRepositoryImpl(this._dao, {Uuid? uuid, DateTime Function()? now})
      : _uuid = uuid ?? const Uuid(),
        _now = now ?? DateTime.now;

  final TrackerDao _dao;
  final Uuid _uuid;
  final DateTime Function() _now;

  Tracker _toDomain(TrackerRow row) => Tracker(
        id: row.id,
        title: row.title,
        note: row.note,
        category: TrackerCategory.fromIndex(row.category),
        archived: row.archived,
        doneCount: row.doneCount,
        totalCount: row.totalCount,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  TrackerItem _itemToDomain(TrackerItemRow row) => TrackerItem(
        id: row.id,
        trackerId: row.trackerId,
        title: row.title,
        done: row.done,
        sortOrder: row.sortOrder,
        createdAt: row.createdAt,
      );

  @override
  Stream<List<Tracker>> watchTrackers({bool archived = false}) {
    return _dao
        .watchTrackers(archived: archived)
        .map((rows) => rows.map(_toDomain).toList());
  }

  @override
  Future<Result<Tracker>> getTracker(String id) async {
    try {
      final row = await _dao.findById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(_toDomain(row));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Tracker>> createTracker(TrackerDraft draft) async {
    if (draft.title.trim().isEmpty) {
      return const FailureResult(ValidationFailure('Title is required.'));
    }
    try {
      final id = _uuid.v4();
      final now = _now();
      final titles = draft.itemTitles
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .toList();
      await _dao.createTracker(
        TrackersCompanion.insert(
          id: id,
          title: draft.title.trim(),
          note: Value(draft.note),
          category: Value(draft.category.index),
          createdAt: now,
          updatedAt: now,
        ),
        [
          for (var i = 0; i < titles.length; i++)
            TrackerItemsCompanion.insert(
              id: _uuid.v4(),
              trackerId: id,
              title: titles[i],
              sortOrder: Value(i),
              createdAt: now,
            ),
        ],
      );
      final row = await _dao.findById(id);
      return Success(_toDomain(row!));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<Tracker>> updateTracker(Tracker tracker) async {
    if (tracker.title.trim().isEmpty) {
      return const FailureResult(ValidationFailure('Title is required.'));
    }
    try {
      final existing = await _dao.findById(tracker.id);
      if (existing == null) return const FailureResult(NotFoundFailure());
      final ok = await _dao.updateTracker(
        existing.copyWith(
          title: tracker.title.trim(),
          note: Value(tracker.note),
          category: tracker.category.index,
          archived: tracker.archived,
          updatedAt: _now(),
        ),
      );
      if (!ok) return const FailureResult(NotFoundFailure());
      final row = await _dao.findById(tracker.id);
      return Success(_toDomain(row!));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteTracker(String id) async {
    try {
      final count = await _dao.deleteTracker(id);
      if (count == 0) return const FailureResult(NotFoundFailure());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<List<TrackerItem>> watchItems(String trackerId) {
    return _dao
        .watchItems(trackerId)
        .map((rows) => rows.map(_itemToDomain).toList());
  }

  @override
  Future<Result<Tracker>> addItem(String trackerId, String title) async {
    if (title.trim().isEmpty) {
      return const FailureResult(ValidationFailure('Item is required.'));
    }
    try {
      final now = _now();
      final existing = await _dao.watchItems(trackerId).first;
      await _dao.addItem(
        TrackerItemsCompanion.insert(
          id: _uuid.v4(),
          trackerId: trackerId,
          title: title.trim(),
          sortOrder: Value(existing.length),
          createdAt: now,
        ),
        now,
      );
      final row = await _dao.findById(trackerId);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(_toDomain(row));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> setItemDone(String itemId, bool done) async {
    try {
      await _dao.setItemDone(itemId, done, _now());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteItem(String itemId) async {
    try {
      await _dao.deleteItem(itemId, _now());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
