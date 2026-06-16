import 'package:drift/drift.dart';

/// A single time-blocked entry in a day's plan (daily-plan feature).
///
/// A "daily plan" is simply the set of entries sharing the same [date]. Times
/// are stored as minutes-from-midnight so they sort cleanly and stay timezone-
/// free; the date is stored date-only (midnight) for grouping.
@DataClassName('PlanEntryRow')
class PlanEntries extends Table {
  TextColumn get id => text()();

  /// The plan day (date-only / midnight).
  DateTimeColumn get date => dateTime()();

  /// Start time as minutes from midnight (0..1439).
  IntColumn get startMinute => integer()();

  /// Optional end time as minutes from midnight (0..1439).
  IntColumn get endMinute => integer().nullable()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get note => text().nullable()();

  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Index into the pastel accent palette used to colour the entry.
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
