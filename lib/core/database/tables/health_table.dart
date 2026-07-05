import 'package:drift/drift.dart';

/// Singleton table (always at most one row, id = 1) holding the user's body
/// measurements for the BMI card on the Health tab.
@DataClassName('HealthProfileRow')
class HealthProfiles extends Table {
  /// Fixed primary key; the app maintains a single row with id = 1.
  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Index of the `Gender` enum (male, female).
  IntColumn get gender => integer()();

  RealColumn get heightCm => real()();

  RealColumn get weightKg => real()();

  /// Whether meal recommendations may use the device location, so dishes match
  /// what's commonly eaten where the user lives.
  BoolColumn get useLocation =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// One AI-recommended meal card on the Health tab. At most three rows, keyed
/// by the `MealType` index (0 breakfast, 1 lunch, 2 dinner) so regenerating a
/// plan simply replaces them.
@DataClassName('MealRow')
class Meals extends Table {
  /// Index of the `MealType` enum; doubles as the primary key.
  IntColumn get mealType => integer()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get description => text().nullable()();

  IntColumn get calories => integer().withDefault(const Constant(0))();

  RealColumn get proteinG => real().withDefault(const Constant(0))();

  RealColumn get carbsG => real().withDefault(const Constant(0))();

  RealColumn get fatG => real().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {mealType};
}
