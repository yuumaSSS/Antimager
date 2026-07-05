import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/health_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/health_profile.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/health_repository.dart';

/// Drift-backed implementation of [HealthRepository].
class HealthRepositoryImpl implements HealthRepository {
  HealthRepositoryImpl(this._dao, {DateTime Function()? now})
      : _now = now ?? DateTime.now;

  final HealthDao _dao;
  final DateTime Function() _now;

  HealthProfile _profileToDomain(HealthProfileRow row) => HealthProfile(
        gender: Gender.fromIndex(row.gender),
        heightCm: row.heightCm,
        weightKg: row.weightKg,
        useLocation: row.useLocation,
        updatedAt: row.updatedAt,
      );

  Meal _mealToDomain(MealRow row) => Meal(
        type: MealType.fromIndex(row.mealType),
        title: row.title,
        description: row.description,
        calories: row.calories,
        proteinG: row.proteinG,
        carbsG: row.carbsG,
        fatG: row.fatG,
        updatedAt: row.updatedAt,
      );

  MealsCompanion _mealToRow(Meal meal, DateTime now) => MealsCompanion.insert(
        mealType: Value(meal.type.index),
        title: meal.title,
        description: Value(meal.description),
        calories: Value(meal.calories),
        proteinG: Value(meal.proteinG),
        carbsG: Value(meal.carbsG),
        fatG: Value(meal.fatG),
        updatedAt: now,
      );

  Result<void>? _validateMeal(Meal meal) {
    if (meal.title.trim().isEmpty) {
      return const FailureResult(ValidationFailure('A meal needs a title.'));
    }
    return null;
  }

  @override
  Stream<HealthProfile?> watchProfile() {
    return _dao
        .watchProfile()
        .map((row) => row == null ? null : _profileToDomain(row));
  }

  @override
  Future<Result<HealthProfile?>> getProfile() async {
    try {
      final row = await _dao.getProfile();
      return Success(row == null ? null : _profileToDomain(row));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> saveProfile(HealthProfile profile) async {
    if (profile.heightCm < 50 || profile.heightCm > 280) {
      return const FailureResult(
        ValidationFailure('Height must be between 50 and 280 cm.'),
      );
    }
    if (profile.weightKg < 10 || profile.weightKg > 500) {
      return const FailureResult(
        ValidationFailure('Weight must be between 10 and 500 kg.'),
      );
    }
    try {
      await _dao.saveProfile(
        HealthProfilesCompanion.insert(
          gender: profile.gender.index,
          heightCm: profile.heightCm,
          weightKg: profile.weightKg,
          useLocation: Value(profile.useLocation),
          updatedAt: _now(),
        ),
      );
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Stream<List<Meal>> watchMeals() {
    return _dao.watchMeals().map((rows) => rows.map(_mealToDomain).toList());
  }

  @override
  Future<Result<List<Meal>>> getMeals() async {
    try {
      final rows = await _dao.getMeals();
      return Success(rows.map(_mealToDomain).toList());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> upsertMeal(Meal meal) async {
    final invalid = _validateMeal(meal);
    if (invalid != null) return invalid;
    try {
      await _dao.upsertMeal(_mealToRow(meal, _now()));
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> replaceMeals(List<Meal> meals) async {
    for (final meal in meals) {
      final invalid = _validateMeal(meal);
      if (invalid != null) return invalid;
    }
    try {
      final now = _now();
      await _dao.replaceMeals([for (final m in meals) _mealToRow(m, now)]);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
