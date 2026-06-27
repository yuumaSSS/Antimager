import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/tracker_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/tracker.dart';
import '../../domain/entities/tracker_category.dart';
import '../../domain/entities/tracker_entry.dart';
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
        unit: row.unit,
        target: row.target,
        current: row.current,
        archived: row.archived,
        createdAt: row.createdAt,
        updatedAt: row.updatedAt,
      );

  TrackerEntry _entryToDomain(TrackerEntryRow row) => TrackerEntry(
        id: row.id,
        trackerId: row.trackerId,
        amount: row.amount,
        note: row.note,
        loggedAt: row.loggedAt,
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
    if (draft.target != null && draft.target! <= 0) {
      return const FailureResult(
        ValidationFailure('Target must be greater than zero.'),
      );
    }
    try {
      final id = _uuid.v4();
      final now = _now();
      await _dao.insertTracker(
        TrackersCompanion.insert(
          id: id,
          title: draft.title.trim(),
          note: Value(draft.note),
          category: Value(draft.category.index),
          unit: Value(draft.unit),
          target: Value(draft.target),
          current: Value(draft.initialValue),
          createdAt: now,
          updatedAt: now,
        ),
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
      final ok = await _dao.updateTracker(
        TrackerRow(
          id: tracker.id,
          title: tracker.title.trim(),
          note: tracker.note,
          category: tracker.category.index,
          unit: tracker.unit,
          target: tracker.target,
          current: tracker.current,
          archived: tracker.archived,
          createdAt: tracker.createdAt,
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
  Stream<List<TrackerEntry>> watchEntries(String trackerId) {
    return _dao
        .watchEntries(trackerId)
        .map((rows) => rows.map(_entryToDomain).toList());
  }

  @override
  Future<Result<Tracker>> logProgress(
    String trackerId,
    double amount, {
    String? note,
  }) async {
    if (amount == 0) {
      return const FailureResult(ValidationFailure('Enter an amount.'));
    }
    try {
      final now = _now();
      await _dao.addEntry(
        TrackerEntriesCompanion.insert(
          id: _uuid.v4(),
          trackerId: trackerId,
          amount: amount,
          note: Value(note),
          loggedAt: now,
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
  Future<Result<void>> deleteEntry(String entryId) async {
    try {
      await _dao.deleteEntry(entryId, _now());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
