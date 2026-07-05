import '../../../../core/utils/result.dart';
import '../entities/health_profile.dart';
import '../entities/meal.dart';

/// Contract for the Health tab's persistence: the singleton BMI profile and
/// the three recommended-meal cards.
abstract interface class HealthRepository {
  /// Streams the profile, or null while the user hasn't set one.
  Stream<HealthProfile?> watchProfile();

  Future<Result<HealthProfile?>> getProfile();

  Future<Result<void>> saveProfile(HealthProfile profile);

  /// Streams the meal cards in breakfast→dinner order (up to three).
  Stream<List<Meal>> watchMeals();

  Future<Result<List<Meal>>> getMeals();

  /// Creates or overwrites the card for the meal's [Meal.type].
  Future<Result<void>> upsertMeal(Meal meal);

  /// Atomically replaces the whole meal plan.
  Future<Result<void>> replaceMeals(List<Meal> meals);
}
