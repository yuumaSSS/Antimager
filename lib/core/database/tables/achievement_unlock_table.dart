import 'package:drift/drift.dart';

/// Persisted record that an achievement/badge has been unlocked (PRD §5 Nice
/// to Have — gamification follow-up).
///
/// The achievement catalogue itself lives in the domain layer; this table only
/// stores which ones the user has earned and when, so the badge grid and the
/// "newly unlocked" celebration survive restarts.
@DataClassName('AchievementUnlockRow')
class AchievementUnlocks extends Table {
  /// Stable achievement key (matches the domain catalogue id).
  TextColumn get id => text()();

  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
