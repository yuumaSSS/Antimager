import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/daily_plan_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/repositories/daily_plan_repository.dart';
import '../mappers/plan_entry_mapper.dart';

/// Drift-backed implementation of [DailyPlanRepository].
class DailyPlanRepositoryImpl implements DailyPlanRepository {
  DailyPlanRepositoryImpl(this._dao, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final DailyPlanDao _dao;
  final Uuid _uuid;

  static DateTime _dayOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Validates a draft/entry's fields. Returns an error message, or null if ok.
  static String? _validate({
    required String title,
    required int startMinute,
    required int? endMinute,
  }) {
    if (title.trim().isEmpty) return 'Title is required.';
    if (startMinute < 0 || startMinute > 1439) {
      return 'Start time is out of range.';
    }
    if (endMinute != null) {
      if (endMinute < 0 || endMinute > 1439) return 'End time is out of range.';
      if (endMinute <= startMinute) return 'End time must be after start time.';
    }
    return null;
  }

  @override
  Stream<List<PlanEntry>> watchEntriesForDate(DateTime date) {
    return _dao.watchForDate(date).map(
          (rows) => rows.map((r) => r.toDomain()).toList(),
        );
  }

  @override
  Future<Result<List<PlanEntry>>> entriesForDate(DateTime date) async {
    try {
      final rows = await _dao.getForDate(date);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<PlanEntry>>> upcomingEntries(DateTime day) async {
    try {
      final rows = await _dao.getFrom(day);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanEntry>> getEntry(String id) async {
    try {
      final row = await _dao.findById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(row.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanEntry>> addEntry(PlanEntryDraft draft) async {
    final error = _validate(
      title: draft.title,
      startMinute: draft.startMinute,
      endMinute: draft.endMinute,
    );
    if (error != null) return FailureResult(ValidationFailure(error));

    try {
      final id = _uuid.v4();
      await _dao.insertEntry(
        PlanEntriesCompanion.insert(
          id: id,
          date: _dayOnly(draft.date),
          startMinute: draft.startMinute,
          endMinute: Value(draft.endMinute),
          title: draft.title.trim(),
          note: Value(draft.note),
          colorIndex: Value(draft.colorIndex),
          createdAt: DateTime.now(),
        ),
      );
      final row = await _dao.findById(id);
      return Success(row!.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanEntry>> updateEntry(PlanEntry entry) async {
    final error = _validate(
      title: entry.title,
      startMinute: entry.startMinute,
      endMinute: entry.endMinute,
    );
    if (error != null) return FailureResult(ValidationFailure(error));

    try {
      final ok = await _dao.updateEntry(entry.toRow());
      if (!ok) return const FailureResult(NotFoundFailure());
      return Success(entry);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> setDone(String id, bool done) async {
    try {
      await _dao.setDone(id, done);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteEntry(String id) async {
    try {
      final count = await _dao.deleteEntry(id);
      if (count == 0) return const FailureResult(NotFoundFailure());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
