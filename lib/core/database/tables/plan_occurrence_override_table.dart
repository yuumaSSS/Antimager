import 'package:drift/drift.dart';

/// A per-occurrence **exception** to a recurring `PlanSeries` — the iCalendar
/// "override" record, keyed by the occurrence's original date (RECURRENCE-ID).
///
/// Most occurrences have no row here; one is created lazily only when a single
/// day is changed: marked [done], [cancelled] ("delete this day only"), or
/// edited (the nullable content columns hold the changed values, `null` meaning
/// "inherit from the series"). This keeps recurring plans sparse — no
/// materialisation, no duplicate rows.
@DataClassName('PlanOccurrenceOverrideRow')
class PlanOccurrenceOverrides extends Table {
  TextColumn get id => text()();

  /// The `PlanSeries` this overrides. Deleting a series clears its overrides in
  /// the same transaction (see `DailyPlanDao.deleteSeries`).
  TextColumn get seriesId => text()();

  /// The original occurrence date this row overrides (date-only).
  DateTimeColumn get originalDate => dateTime()();

  /// "Delete this day only": the occurrence is hidden but the series continues.
  BoolColumn get cancelled => boolean().withDefault(const Constant(false))();

  /// Per-occurrence completion state.
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Whether this occurrence's reminder has already fired (set by the poller).
  BoolColumn get reminderFired =>
      boolean().withDefault(const Constant(false))();

  // ---- Changed content (null = inherit from the series) ----
  IntColumn get startMinute => integer().nullable()();
  IntColumn get endMinute => integer().nullable()();
  TextColumn get title => text().nullable()();
  TextColumn get note => text().nullable()();
  IntColumn get colorIndex => integer().nullable()();

  /// Per-occurrence location override. [latitude] null means "inherit the
  /// series location" (consistent with the other content columns); a non-null
  /// [latitude] replaces it for this day only.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get locationName => text().nullable()();

  /// Per-occurrence link override; null means "inherit the series link".
  TextColumn get link => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};

  /// At most one override per (series, date).
  @override
  List<Set<Column>> get uniqueKeys => [
        {seriesId, originalDate},
      ];
}
