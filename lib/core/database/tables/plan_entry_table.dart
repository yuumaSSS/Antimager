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

  /// Set when this row was materialised from a recurring `PlanTemplates` series;
  /// null for a manually created one-off entry. Used to target a single
  /// occurrence vs. its whole series, and to dedupe materialisation.
  TextColumn get templateId => text().nullable()();

  /// Tombstone for "delete this day only" on a recurring occurrence: the row is
  /// kept (so materialisation won't recreate it) but hidden from the UI.
  BoolColumn get skipped => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
