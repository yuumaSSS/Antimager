import 'dart:async';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/daily_plan_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/occurrence_ref.dart';
import '../../domain/entities/plan_entry.dart';
import '../../domain/entities/plan_location.dart';
import '../../domain/entities/plan_series.dart';
import '../../domain/entities/recurrence_rule.dart';
import '../../domain/repositories/daily_plan_repository.dart';
import '../../domain/services/plan_recurrence_service.dart';
import '../mappers/plan_entry_mapper.dart';
import '../mappers/plan_series_mapper.dart';

/// Drift-backed implementation of [DailyPlanRepository].
///
/// A day's entries are the union of one-off `PlanEntries` rows and the
/// occurrences of active `PlanSeries` for that date, with any
/// `PlanOccurrenceOverrides` applied (cancelled occurrences hidden, edited ones
/// patched). Occurrences are computed by [PlanRecurrenceService] — never
/// materialised — so there are no duplicate rows or materialisation races.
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

  /// Validates content fields shared by entries and series. Returns an error
  /// message, or null if ok.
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

  // ---- Reads ----

  @override
  Stream<List<PlanEntry>> watchEntriesForDate(DateTime date) {
    final day = _dayOnly(date);
    return _combineLatest3(
      _dao.watchForDate(day),
      _dao.watchActiveSeries(),
      _dao.watchOverridesForDate(day),
      (entries, series, overrides) => _merge(day, entries, series, overrides),
    );
  }

  @override
  Future<Result<List<PlanEntry>>> entriesForDate(DateTime date) async {
    try {
      final day = _dayOnly(date);
      final entries = await _dao.getForDate(day);
      final series = await _dao.activeSeries();
      final overrides = await _dao.overridesForDate(day);
      return Success(_merge(day, entries, series, overrides));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  /// Builds the day's view from the three inputs (already scoped to [day]).
  List<PlanEntry> _merge(
    DateTime day,
    List<PlanEntryRow> entries,
    List<PlanSeriesRow> series,
    List<PlanOccurrenceOverrideRow> overrides,
  ) {
    final overrideBySeries = {for (final o in overrides) o.seriesId: o};
    final result = <PlanEntry>[for (final r in entries) r.toDomain()];

    for (final row in series) {
      final s = row.toDomain();
      if (!_recurrence.occursOn(s.rule, day)) continue;
      final override = overrideBySeries[s.id];
      if (override != null && override.cancelled) continue;
      result.add(_occurrenceView(s, day, override));
    }

    result.sort((a, b) {
      final byStart = a.startMinute.compareTo(b.startMinute);
      return byStart != 0 ? byStart : a.createdAt.compareTo(b.createdAt);
    });
    return result;
  }

  /// A recurring occurrence as a synthetic [PlanEntry], with any override
  /// applied (null override fields inherit the series content).
  PlanEntry _occurrenceView(
    PlanSeries s,
    DateTime day,
    PlanOccurrenceOverrideRow? o,
  ) {
    return PlanEntry(
      id: OccurrenceRef(seriesId: s.id, date: day).toId(),
      date: day,
      startMinute: o?.startMinute ?? s.startMinute,
      endMinute: o?.endMinute ?? s.endMinute,
      title: o?.title ?? s.title,
      note: o?.note ?? s.note,
      done: o?.done ?? false,
      colorIndex: o?.colorIndex ?? s.colorIndex,
      reminderFired: o?.reminderFired ?? false,
      // A non-null override latitude replaces the series location for this day;
      // otherwise the occurrence inherits the series' own location.
      location: o?.latitude != null
          ? PlanLocation(
              latitude: o!.latitude!,
              longitude: o.longitude!,
              name: o.locationName,
            )
          : s.location,
      link: o?.link ?? s.link,
      seriesId: s.id,
      occurrenceDate: day,
      createdAt: s.createdAt,
    );
  }

  @override
  Future<Result<List<PlanEntry>>> upcomingEntries(DateTime day) async {
    // One-off entries only; recurring reminders are armed from series directly
    // (a later phase), so this keeps the existing re-arm path unchanged.
    try {
      final rows = await _dao.getFrom(day);
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanEntry>> getEntry(String id) async {
    final ref = OccurrenceRef.tryParse(id);
    if (ref != null) return _getOccurrence(ref);
    try {
      final row = await _dao.findById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(row.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  Future<Result<PlanEntry>> _getOccurrence(OccurrenceRef ref) async {
    try {
      final row = await _dao.findSeriesById(ref.seriesId);
      if (row == null) return const FailureResult(NotFoundFailure());
      final s = row.toDomain();
      if (!_recurrence.occursOn(s.rule, ref.date)) {
        return const FailureResult(NotFoundFailure());
      }
      final override = await _dao.findOverride(ref.seriesId, ref.date);
      if (override != null && override.cancelled) {
        return const FailureResult(NotFoundFailure());
      }
      return Success(_occurrenceView(s, ref.date, override));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  // ---- One-off entry writes (recurring ids route to overrides) ----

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
          latitude: Value(draft.location?.latitude),
          longitude: Value(draft.location?.longitude),
          locationName: Value(draft.location?.name),
          link: Value(draft.link),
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

    final ref = OccurrenceRef.tryParse(entry.id);
    if (ref != null) {
      // Single-day edit of a recurring occurrence → content override.
      final upsert = await _upsertOverride(
        ref,
        startMinute: Value(entry.startMinute),
        endMinute: Value(entry.endMinute),
        title: Value(entry.title.trim()),
        note: Value(entry.note),
        colorIndex: Value(entry.colorIndex),
        latitude: Value(entry.location?.latitude),
        longitude: Value(entry.location?.longitude),
        locationName: Value(entry.location?.name),
        link: Value(entry.link),
      );
      return upsert.fold(FailureResult.new, (_) => Success(entry));
    }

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
    final ref = OccurrenceRef.tryParse(id);
    if (ref != null) return _upsertOverride(ref, done: done);
    try {
      await _dao.setDone(id, done);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteEntry(String id) async {
    final ref = OccurrenceRef.tryParse(id);
    if (ref != null) {
      // "Delete this day only" for a recurring occurrence: cancel it.
      return _upsertOverride(ref, cancelled: true);
    }
    try {
      final count = await _dao.deleteEntry(id);
      if (count == 0) return const FailureResult(NotFoundFailure());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  /// Creates or patches the override row for one occurrence. Only the named
  /// fields change; the rest are preserved (insert defaults them).
  Future<Result<void>> _upsertOverride(
    OccurrenceRef ref, {
    bool? cancelled,
    bool? done,
    bool? reminderFired,
    Value<int?> startMinute = const Value.absent(),
    Value<int?> endMinute = const Value.absent(),
    Value<String?> title = const Value.absent(),
    Value<String?> note = const Value.absent(),
    Value<int?> colorIndex = const Value.absent(),
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<String?> locationName = const Value.absent(),
    Value<String?> link = const Value.absent(),
  }) async {
    try {
      final existing = await _dao.findOverride(ref.seriesId, ref.date);
      final changes = PlanOccurrenceOverridesCompanion(
        cancelled: cancelled == null ? const Value.absent() : Value(cancelled),
        done: done == null ? const Value.absent() : Value(done),
        reminderFired:
            reminderFired == null ? const Value.absent() : Value(reminderFired),
        startMinute: startMinute,
        endMinute: endMinute,
        title: title,
        note: note,
        colorIndex: colorIndex,
        latitude: latitude,
        longitude: longitude,
        locationName: locationName,
        link: link,
      );
      if (existing == null) {
        await _dao.insertOverride(
          PlanOccurrenceOverridesCompanion.insert(
            id: _uuid.v4(),
            seriesId: ref.seriesId,
            originalDate: ref.date,
            createdAt: DateTime.now(),
            cancelled: changes.cancelled,
            done: changes.done,
            reminderFired: changes.reminderFired,
            startMinute: changes.startMinute,
            endMinute: changes.endMinute,
            title: changes.title,
            note: changes.note,
            colorIndex: changes.colorIndex,
            latitude: changes.latitude,
            longitude: changes.longitude,
            locationName: changes.locationName,
            link: changes.link,
          ),
        );
      } else {
        await _dao.writeOverride(existing.id, changes);
      }
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  // ---- Recurring series ----

  @override
  Stream<List<PlanSeries>> watchActiveSeries() =>
      _dao.watchActiveSeries().map(
            (rows) => rows.map((r) => r.toDomain()).toList(),
          );

  @override
  Future<Result<List<PlanSeries>>> activeSeries() async {
    try {
      final rows = await _dao.activeSeries();
      return Success(rows.map((r) => r.toDomain()).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanSeries>> getSeries(String id) async {
    try {
      final row = await _dao.findSeriesById(id);
      if (row == null) return const FailureResult(NotFoundFailure());
      return Success(row.toDomain());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanSeries>> addSeries(PlanSeriesDraft draft) async {
    final error = _validateSeries(
      title: draft.title,
      startMinute: draft.startMinute,
      endMinute: draft.endMinute,
      rule: draft.rule,
    );
    if (error != null) return FailureResult(ValidationFailure(error));

    final series = PlanSeries(
      id: _uuid.v4(),
      startMinute: draft.startMinute,
      endMinute: draft.endMinute,
      title: draft.title.trim(),
      note: draft.note,
      colorIndex: draft.colorIndex,
      location: draft.location,
      link: draft.link,
      rule: _normalizeRule(draft.rule),
      createdAt: DateTime.now(),
    );
    try {
      await _dao.insertSeries(series.toRow().toCompanion(false));
      return Success(series);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanSeries>> updateSeries(PlanSeries series) async {
    final normalized = series.copyWith(rule: _normalizeRule(series.rule));
    final error = _validateSeries(
      title: normalized.title,
      startMinute: normalized.startMinute,
      endMinute: normalized.endMinute,
      rule: normalized.rule,
    );
    if (error != null) return FailureResult(ValidationFailure(error));

    try {
      final ok = await _dao.updateSeries(normalized.toRow());
      if (!ok) return const FailureResult(NotFoundFailure());
      return Success(normalized);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteSeries(String id) async {
    try {
      final count = await _dao.deleteSeries(id);
      if (count == 0) return const FailureResult(NotFoundFailure());
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> endSeries(String seriesId, DateTime lastDay) async {
    final row = await _dao.findSeriesById(seriesId);
    if (row == null) return const FailureResult(NotFoundFailure());
    final series = row.toDomain();
    final last = _dayOnly(lastDay);

    // Nothing would remain — drop the series (and its overrides) entirely.
    if (last.isBefore(_dayOnly(series.rule.startDate))) {
      return deleteSeries(seriesId);
    }

    final truncated = series.copyWith(
      rule: series.rule.copyWith(until: () => last),
    );
    final update = await updateSeries(truncated);
    if (update case FailureResult(:final failure)) return FailureResult(failure);
    try {
      await _dao.clearOverridesFrom(
        seriesId,
        last.add(const Duration(days: 1)),
      );
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<PlanSeries>> splitSeries({
    required PlanSeries original,
    required DateTime fromDate,
    required PlanSeriesDraft newPart,
  }) async {
    final from = _dayOnly(fromDate);

    // Splitting at/before the start means the change applies to the whole
    // series — just update it in place (keeping the original start anchor).
    if (!from.isAfter(_dayOnly(original.rule.startDate))) {
      final whole = original.copyWith(
        startMinute: newPart.startMinute,
        endMinute: () => newPart.endMinute,
        title: newPart.title,
        note: () => newPart.note,
        colorIndex: newPart.colorIndex,
        location: () => newPart.location,
        link: () => newPart.link,
        rule: newPart.rule.copyWith(startDate: original.rule.startDate),
      );
      return updateSeries(whole);
    }

    // Truncate the original to end the day before the split.
    final truncated = original.copyWith(
      rule: original.rule.copyWith(
        until: () => from.subtract(const Duration(days: 1)),
      ),
    );
    final update = await updateSeries(truncated);
    if (update case FailureResult(:final failure)) return FailureResult(failure);

    try {
      await _dao.clearOverridesFrom(original.id, from);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }

    // Create the new forward-going series anchored at the split date.
    return addSeries(
      PlanSeriesDraft(
        startMinute: newPart.startMinute,
        endMinute: newPart.endMinute,
        title: newPart.title,
        note: newPart.note,
        colorIndex: newPart.colorIndex,
        location: newPart.location,
        link: newPart.link,
        rule: newPart.rule.copyWith(startDate: from),
      ),
    );
  }

  @override
  Future<Result<List<PlanEntry>>> dueRecurringReminders(DateTime now) async {
    try {
      final series = await _dao.activeSeries();
      if (series.isEmpty) return const Success([]);
      final today = _dayOnly(now);
      final due = <PlanEntry>[];
      // Today plus yesterday, so a late-night occurrence whose reminder window
      // crosses midnight is still caught.
      for (final offset in const [0, -1]) {
        final day = today.add(Duration(days: offset));
        for (final row in series) {
          final s = row.toDomain();
          if (!_recurrence.occursOn(s.rule, day)) continue;
          final override = await _dao.findOverride(s.id, day);
          if (override != null &&
              (override.cancelled ||
                  override.done ||
                  override.reminderFired)) {
            continue;
          }
          final start = day.add(Duration(minutes: s.startMinute));
          final when = start.subtract(AppConstants.planReminderLead);
          final elapsed = now.difference(when);
          if (elapsed.isNegative || elapsed > AppConstants.planReminderGrace) {
            continue;
          }
          due.add(_occurrenceView(s, day, override));
        }
      }
      return Success(due);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> markRecurringReminderFired(String occurrenceId) async {
    final ref = OccurrenceRef.tryParse(occurrenceId);
    if (ref == null) {
      return const FailureResult(ValidationFailure('Not a recurring id.'));
    }
    return _upsertOverride(ref, reminderFired: true);
  }

  static String? _validateSeries({
    required String title,
    required int startMinute,
    required int? endMinute,
    required RecurrenceRule rule,
  }) {
    final content =
        _validate(title: title, startMinute: startMinute, endMinute: endMinute);
    if (content != null) return content;
    return rule.validate();
  }

  /// Normalises a rule's dates to date-only so counting is stable.
  static RecurrenceRule _normalizeRule(RecurrenceRule rule) => rule.copyWith(
        startDate: _dayOnly(rule.startDate),
        until: () => rule.until == null ? null : _dayOnly(rule.until!),
      );
}

/// Combines the latest values of three streams. Emits once all three have
/// produced a value, then on every subsequent change. Single-subscription —
/// matches how `StreamProvider` listens. (Avoids adding an rxdart dependency
/// for one call site.)
Stream<R> _combineLatest3<A, B, C, R>(
  Stream<A> sa,
  Stream<B> sb,
  Stream<C> sc,
  R Function(A, B, C) combine,
) {
  late StreamController<R> controller;
  StreamSubscription<A>? subA;
  StreamSubscription<B>? subB;
  StreamSubscription<C>? subC;
  late A a;
  late B b;
  late C c;
  var hasA = false, hasB = false, hasC = false;

  void emit() {
    if (hasA && hasB && hasC) controller.add(combine(a, b, c));
  }

  controller = StreamController<R>(
    onListen: () {
      subA = sa.listen((v) {
        a = v;
        hasA = true;
        emit();
      }, onError: controller.addError);
      subB = sb.listen((v) {
        b = v;
        hasB = true;
        emit();
      }, onError: controller.addError);
      subC = sc.listen((v) {
        c = v;
        hasC = true;
        emit();
      }, onError: controller.addError);
    },
    onCancel: () async {
      await subA?.cancel();
      await subB?.cancel();
      await subC?.cancel();
    },
  );
  return controller.stream;
}
