import 'package:drift/drift.dart';

/// Persistent table for Eisenhower-matrix tasks (PRD §6.1).
///
/// Active, completed and archived tasks all live here, distinguished by
/// [status]. "Task history" is simply the set of completed rows, ordered by
/// [completedAt] and pruned to [AppConstants.maxCompletedTaskHistory].
@DataClassName('TaskRow')
class Tasks extends Table {
  /// UUID primary key.
  TextColumn get id => text()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get description => text().nullable()();

  /// Eisenhower quadrant, stored as the enum index (0..3).
  IntColumn get quadrant => integer()();

  /// Optional deadline (date + time).
  DateTimeColumn get deadline => dateTime().nullable()();

  /// Game-points value (1..10), validated in the domain layer.
  IntColumn get points => integer()();

  /// Task status, stored as the enum index (active/completed/archived).
  IntColumn get status => integer().withDefault(const Constant(0))();

  /// Recurrence rule, stored as the enum index (none/daily/weekly/monthly).
  /// When a recurring task is completed, the next occurrence is spawned with a
  /// shifted deadline (PRD §6.1 follow-up).
  IntColumn get recurrence => integer().withDefault(const Constant(0))();

  /// Whether the deadline-miss penalty has already been applied. Guarantees
  /// the penalty runs exactly once (PRD §6.1).
  BoolColumn get penaltyApplied =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  DateTimeColumn get completedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
