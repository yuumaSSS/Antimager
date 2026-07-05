import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../chatbot/presentation/providers/chatbot_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/locality_resolver.dart';
import '../../data/repositories/health_repository_impl.dart';
import '../../domain/entities/health_profile.dart';
import '../../domain/entities/meal.dart';
import '../../domain/repositories/health_repository.dart';
import '../../domain/usecases/generate_meal_plan.dart';

/// The health repository, wired to the shared database.
final healthRepositoryProvider = Provider<HealthRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return HealthRepositoryImpl(db.healthDao, now: ref.watch(clockProvider));
});

/// The user's BMI profile, or null while unset.
final healthProfileProvider = StreamProvider<HealthProfile?>((ref) {
  return ref.watch(healthRepositoryProvider).watchProfile();
});

/// The saved meal recommendation cards, breakfast→dinner.
final mealsProvider = StreamProvider<List<Meal>>((ref) {
  return ref.watch(healthRepositoryProvider).watchMeals();
});

final generateMealPlanProvider = Provider<GenerateMealPlan>((ref) {
  return GenerateMealPlan(
    settingsRepository: ref.watch(settingsRepositoryProvider),
    healthRepository: ref.watch(healthRepositoryProvider),
    resolveService: () => ref.read(aiChatServiceProvider),
    healthTools: ref.watch(healthChatToolsProvider),
    resolveLocality: const GeoLocalityResolver().resolve,
    now: ref.watch(clockProvider),
  );
});

/// Runs the AI meal-plan generation and exposes whether one is in flight, so
/// the Health tab can show progress no matter where it was triggered from
/// (setting the BMI profile or the regenerate button).
class MealGenerationController extends StateNotifier<bool> {
  MealGenerationController(this._ref) : super(false);

  final Ref _ref;

  /// Returns the failure, or null on success. No-op while already running.
  Future<Failure?> generate() async {
    if (state) return null;
    state = true;
    try {
      final result = await _ref.read(generateMealPlanProvider).call();
      return result.fold((f) => f, (_) => null);
    } finally {
      if (mounted) state = false;
    }
  }
}

final mealGenerationProvider =
    StateNotifierProvider<MealGenerationController, bool>(
  (ref) => MealGenerationController(ref),
);
