import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/daily_plan_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/entities/plan_recurrence.dart';
import '../../domain/entities/plan_template.dart';
import '../../domain/repositories/daily_plan_repository.dart';
import '../../domain/services/plan_recurrence_service.dart';
import '../mappers/plan_entry_mapper.dart';
import '../mappers/plan_template_mapper.dart';

/// Drift-backed implementation of [DailyPlanRepository].
class DailyPlanRepositoryImpl implements DailyPlanRepository {
  DailyPlanRepositoryImpl(
    this._dao, {
    Uuid? uuid,
    PlanRecurrenceService? recurrence,
  })  : _uuid = uuid ?? const Uuid(),
        _recurrence = recurrence ?? const PlanRecurrenceService();

  final DailyPlanDao _dao;
  final Uuid _uuid;
  final PlanRecurrenceService _recurrence;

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

  @override
  Future<Result<void>> skipEntry(String id) async {
    try {
      await _dao.skipEntry(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  // ---- Recurring templates ----

  /// Validates a template's schedule fields beyond the shared time checks.
  static String? _validateSchedule(PlanTemplate t) {
    final time = _validate(
      title: t.title,
      startMinute: t.startMinute,
      endMinute: t.endMinute,
    );
    if (time != null) return time;
    if (t.recurrence == PlanRecurrence.everyNDays && t.intervalDays < 1) {
      return 'Interval must be at least 1 day.';
    }
    if (t.recurrence == PlanRecurrence.weekly && t.weekdayMask == 0) {
      return 'Pick at least one weekday.';
    }
    final end = t.endDate;
    if (end != null && _dayOnly(end).isBefore(_dayOnly(t.startDate))) {
      return 'End date must be on or after the start date.';
    }
    return null;
  }

  @override
  Future<Result<PlanTemplate>> addTemplate(PlanTemplateDraft draft) async {
    final template = PlanTemplate(
      id: _uuid.v4(),
      startMinute: draft.startMinute,
      endMinute: draft.endMinute,
      title: draft.title.trim(),
      note: draft.note,
      colorIndex: draft.colorIndex,
      recurrence: draft.recurrence,
      intervalDays: draft.intervalDays,
      weekdayMask: draft.weekdayMask,
      startDate: _dayOnly(draft.startDate),
      endDate: draft.endDate == null ? null : _dayOnly(draft.endDate!),
      createdAt: DateTime.now(),
    );
    final error = _validateSchedule(template);
    if (error != null) return FailureResult(ValidationFailure(error));

    try {
      await _dao.insertTemplate(template.toRow().toCompanion(false));
      return Success(template);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanTemplate>> updateTemplate(PlanTemplate template) async {
    final normalized = template.copyWith(
      startDate: _dayOnly(template.startDate),
      endDate: () =>
          template.endDate == null ? null : _dayOnly(template.endDate!),
    );
    final error = _validateSchedule(normalized);
    if (error != null) return FailureResult(ValidationFailure(error));

    try {
      final ok = await _dao.updateTemplate(normalized.toRow());
      if (!ok) return const FailureResult(NotFoundFailure());
      return Success(normalized);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanTemplate>> getTemplate(String id) async {
    try {
      final row = await _dao.findTemplateById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(row.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<PlanTemplate>>> activeTemplates() async {
    try {
      final rows = await _dao.activeTemplates();
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteTemplate(String id) async {
    try {
      await _dao.deleteTemplate(id);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<PlanEntry>>> pristineFutureSeriesEntries(
    String templateId,
    DateTime fromDay,
  ) async {
    try {
      final rows = await _dao.pristineFutureSeriesEntries(templateId, fromDay);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> clearPristineFutureSeriesEntries(
    String templateId,
    DateTime fromDay,
  ) async {
    try {
      await _dao.deletePristineFutureSeriesEntries(templateId, fromDay);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<PlanEntry>>> materializeForRange(
    DateTime fromDay,
    DateTime toDay,
  ) async {
    try {
      final templates = await _dao.activeTemplates();
      final created = <PlanEntry>[];
      for (final row in templates) {
        final template = row.toDomain();
        final days = _recurrence.occurrences(template, fromDay, toDay);
        for (final day in days) {
          final exists =
              await _dao.hasEntryForTemplateOnDate(template.id, day);
          if (exists) continue;
          final id = _uuid.v4();
          await _dao.insertEntry(
            PlanEntriesCompanion.insert(
              id: id,
              date: _dayOnly(day),
              startMinute: template.startMinute,
              endMinute: Value(template.endMinute),
              title: template.title,
              note: Value(template.note),
              colorIndex: Value(template.colorIndex),
              templateId: Value(template.id),
              createdAt: DateTime.now(),
            ),
          );
          final inserted = await _dao.findById(id);
          if (inserted != null) created.add(inserted.toDomain());
        }
      }
      return Success(created);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
