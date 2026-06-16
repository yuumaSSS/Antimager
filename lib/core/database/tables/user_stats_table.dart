import 'package:drift/drift.dart';

/// Singleton table (always exactly one row, id = 1) holding the user's
/// cumulative gamification state (PRD §6.2, §6.8).
@DataClassName('UserStatsRow')
class UserStats extends Table {
  /// Fixed primary key; the app maintains a single row with id = 1.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Cumulative total points; never negative (floored at 0).
  IntColumn get totalPoints => integer().withDefault(const Constant(0))();

  /// Current consecutive-day completion streak.
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();

  /// Best streak ever achieved.
  IntColumn get longestStreak => integer().withDefault(const Constant(0))();

  /// Calendar date (date-only semantics) of the last day a task was completed.
  /// Used to advance or reset the streak.
  DateTimeColumn get lastCompletionDate => dateTime().nullable()();

  /// Number of "streak freezes" the user owns — each one covers a single
  /// missed day so the streak survives (gamification follow-up).
  IntColumn get streakFreezes => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}
