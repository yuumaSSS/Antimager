import 'package:drift/drift.dart';

/// A *recurring* daily-plan definition — the source of a "habit" that
/// materialises into ordinary [PlanEntries] rows on every matching day.
///
/// One-off entries don't need a template; only repeating plans get one. Times
/// are minutes-from-midnight like [PlanEntries]; dates are stored date-only
/// (midnight). The schedule is described by [recurrence] plus the supporting
/// [intervalDays]/[weekdayMask], bounded by [startDate]..[endDate].
@DataClassName('PlanTemplateRow')
class PlanTemplates extends Table {
  TextColumn get id => text()();

  /// Start time as minutes from midnight (0..1439).
  IntColumn get startMinute => integer()();

  /// Optional end time as minutes from midnight (0..1439).
  IntColumn get endMinute => integer().nullable()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get note => text().nullable()();

  /// Index into the pastel accent palette used to colour generated entries.
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();

  /// Index of the `PlanRecurrence` enum (daily / weekly / everyNDays). Persisted
  /// by index, so the enum's order must not change.
  IntColumn get recurrence => integer()();

  /// Period for the `everyNDays` recurrence (>= 1). Ignored otherwise.
  IntColumn get intervalDays => integer().withDefault(const Constant(1))();

  /// Bitmask of weekdays for the `weekly` recurrence: bit `i` set means the
  /// series occurs on weekday `i + 1` (Mon = bit 0 … Sun = bit 6). 0 otherwise.
  IntColumn get weekdayMask => integer().withDefault(const Constant(0))();

  /// First day the series can appear (date-only). Also the phase anchor for the
  /// `everyNDays` recurrence.
  DateTimeColumn get startDate => dateTime()();

  /// Optional inclusive last day (date-only); null means it repeats forever.
  DateTimeColumn get endDate => dateTime().nullable()();

  /// Whether the series is still generating occurrences.
  BoolColumn get active => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
