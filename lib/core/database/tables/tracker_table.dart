import 'package:drift/drift.dart';

/// A user-defined progress tracker — a goal broken into a checklist of
/// milestone items the user ticks off (a student's "read 30 chapters" as one
/// item per chapter, a project's steps, …). [doneCount]/[totalCount] are kept
/// in sync with the [TrackerItems] rows by `TrackerDao` so a list of trackers
/// renders without loading every item.
@DataClassName('TrackerRow')
class Trackers extends Table {
  TextColumn get id => text()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get note => text().nullable()();

  /// Index of the `TrackerCategory` enum (study, gaming, fitness, …).
  IntColumn get category => integer().withDefault(const Constant(0))();

  BoolColumn get archived => boolean().withDefault(const Constant(false))();

  /// How many checklist items are ticked (denormalised from [TrackerItems]).
  IntColumn get doneCount => integer().withDefault(const Constant(0))();

  /// How many checklist items the tracker has (denormalised from [TrackerItems]).
  IntColumn get totalCount => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One checklist milestone on a [Trackers] row. Cascade-deletes with it.
@DataClassName('TrackerItemRow')
class TrackerItems extends Table {
  TextColumn get id => text()();

  TextColumn get trackerId =>
      text().references(Trackers, #id, onDelete: KeyAction.cascade)();

  TextColumn get title => text().withLength(min: 1, max: 300)();

  BoolColumn get done => boolean().withDefault(const Constant(false))();

  IntColumn get sortOrder => integer().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
