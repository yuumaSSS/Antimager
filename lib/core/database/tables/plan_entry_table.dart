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

  /// Whether the "10 minutes before" reminder has already fired. Set by the
  /// background poller so the reminder shows exactly once; reset when the entry
  /// is edited.
  BoolColumn get reminderFired =>
      boolean().withDefault(const Constant(false))();

  /// Optional location: latitude/longitude of the place this block happens, and
  /// a human-readable [locationName] (reverse-geocoded address or typed label).
  /// All null when no location was set.
  RealColumn get latitude => real().nullable()();
  RealColumn get longitude => real().nullable()();
  TextColumn get locationName => text().nullable()();

  /// Optional URL attached to this block (meeting link, doc, ticket…).
  TextColumn get link => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
