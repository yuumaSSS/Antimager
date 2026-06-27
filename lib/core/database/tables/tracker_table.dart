import 'package:drift/drift.dart';

/// A user-defined progress tracker — a goal the user chips away at over time
/// (e.g. a student's "read 30 chapters", a gamer's "farm 100 ores"). The
/// running total is kept in [current]; [TrackerEntries] holds the log of how it
/// got there so progress is never lost or forgotten.
@DataClassName('TrackerRow')
class Trackers extends Table {
  TextColumn get id => text()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get note => text().nullable()();

  /// Index of the `TrackerCategory` enum (study, gaming, fitness, …).
  IntColumn get category => integer().withDefault(const Constant(0))();

  /// Label for what is being counted (e.g. "chapters", "ores", "hours").
  TextColumn get unit => text().nullable()();

  /// Goal value; null for an open-ended counter with no finish line.
  RealColumn get target => real().nullable()();

  /// Running total accumulated from the logged entries.
  RealColumn get current => real().withDefault(const Constant(0))();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One logged step of progress on a [Trackers] row. Cascade-deletes with it.
@DataClassName('TrackerEntryRow')
class TrackerEntries extends Table {
  TextColumn get id => text()();

  TextColumn get trackerId =>
      text().references(Trackers, #id, onDelete: KeyAction.cascade)();

  /// How much this entry added to the running total (may be negative to fix a
  /// mistake).
  RealColumn get amount => real()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get loggedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
