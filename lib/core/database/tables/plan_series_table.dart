import 'package:drift/drift.dart';

/// A recurring daily-plan definition (a "series"). Stored **once**; its
/// occurrences are computed on read by `PlanRecurrenceService` rather than
/// materialised into rows — only deviations live in `PlanOccurrenceOverrides`.
///
/// Times are minutes-from-midnight (like `PlanEntries`); the recurrence dates
/// are stored date-only. The recurrence rule is the [frequency] index plus its
/// supporting [interval]/[weekdayMask], bounded by [startDate]..[untilDate].
@DataClassName('PlanSeriesRow')
class PlanSeries extends Table {
  TextColumn get id => text()();

  /// Start time as minutes from midnight (0..1439).
  IntColumn get startMinute => integer()();

  /// Optional end time as minutes from midnight (0..1439).
  IntColumn get endMinute => integer().nullable()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get note => text().nullable()();

  /// Index into the pastel accent palette used to colour generated occurrences.
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();

  /// Index of the `PlanFrequency` enum (daily / weekly / monthly). Persisted by
  /// index, so the enum's order must not change.
  IntColumn get frequency => integer()();

  /// Repeat every `interval` periods (days / weeks / months). >= 1.
  IntColumn get interval => integer().withDefault(const Constant(1))();

  /// Bitmask of weekdays for the `weekly` frequency: bit `i` set means weekday
  /// `i + 1` (Mon = bit 0 … Sun = bit 6). 0 for daily/monthly.
  IntColumn get weekdayMask => integer().withDefault(const Constant(0))();

  /// First day the series can occur (date-only) and the anchor for counting.
  DateTimeColumn get startDate => dateTime()();

  /// Optional inclusive last day (date-only); null repeats forever.
  DateTimeColumn get untilDate => dateTime().nullable()();

  /// Whether the series is still generating occurrences.
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  /// Optional location shared by every occurrence (see `PlanEntries`). All null
  /// when the series has no location.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get locationName => text().nullable()();

  /// Optional URL shared by every occurrence (see `PlanEntries.link`).
  TextColumn get link => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
