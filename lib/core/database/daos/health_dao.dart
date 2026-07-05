import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/health_table.dart';

part 'health_dao.g.dart';

/// Data-access object for the singleton health profile and the meal-plan rows.
@DriftAccessor(tables: [HealthProfiles, Meals])
class HealthDao extends DatabaseAccessor<AppDatabase> with _$HealthDaoMixin {
  HealthDao(super.db);

  static const int _rowId = 1;

  Stream<HealthProfileRow?> watchProfile() {
    return (select(healthProfiles)..where((p) => p.id.equals(_rowId)))
        .watch()
        .map((rows) => rows.isEmpty ? null : rows.first);
  }

  Future<HealthProfileRow?> getProfile() {
    return (select(healthProfiles)..where((p) => p.id.equals(_rowId)))
        .getSingleOrNull();
  }

  Future<void> saveProfile(HealthProfilesCompanion profile) {
    return into(healthProfiles).insertOnConflictUpdate(
      profile.copyWith(id: const Value(_rowId)),
    );
  }

  Stream<List<MealRow>> watchMeals() {
    return (select(meals)
          ..orderBy([(m) => OrderingTerm.asc(m.mealType)]))
        .watch();
  }

  Future<List<MealRow>> getMeals() {
    return (select(meals)..orderBy([(m) => OrderingTerm.asc(m.mealType)]))
        .get();
  }

  Future<void> upsertMeal(MealsCompanion meal) {
    return into(meals).insertOnConflictUpdate(meal);
  }

  /// Swaps the whole meal plan in one transaction so a regeneration can never
  /// leave a half-replaced mix of old and new meals.
  Future<void> replaceMeals(List<MealsCompanion> rows) {
    return transaction(() async {
      await delete(meals).go();
      for (final row in rows) {
        await into(meals).insert(row);
      }
    });
  }
}
