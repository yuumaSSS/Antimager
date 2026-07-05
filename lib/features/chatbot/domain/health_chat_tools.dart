import '../../health/domain/entities/meal.dart';
import '../../health/domain/repositories/health_repository.dart';
import 'entities/ai_tool.dart';

/// Exposes the Health tab's meal recommendations as AI tools: the model can
/// replace the whole 3-meal plan (`save_meal_plan`) or adjust a single meal
/// (`update_meal`). Used both by the chat assistant (the user asks the coach
/// to change a recommendation) and by the automatic generation that runs when
/// the BMI profile is set or changed.
class HealthChatTools {
  HealthChatTools({
    required HealthRepository healthRepository,
    DateTime Function()? now,
  })  : _health = healthRepository,
        _now = now ?? DateTime.now;

  final HealthRepository _health;
  final DateTime Function() _now;

  static const _names = {'save_meal_plan', 'update_meal'};

  Set<String> get toolNames => _names;

  static const _mealFields = {
    'type': 'object',
    'properties': {
      'title': {
        'type': 'string',
        'description': 'Short dish name, e.g. "Oatmeal with banana".',
      },
      'description': {
        'type': 'string',
        'description':
            'One or two sentences: what the meal is and roughly the portions.',
      },
      'calories': {
        'type': 'integer',
        'description': 'Estimated energy in kcal.',
      },
      'protein_g': {'type': 'number', 'description': 'Protein in grams.'},
      'carbs_g': {'type': 'number', 'description': 'Carbohydrates in grams.'},
      'fat_g': {'type': 'number', 'description': 'Fat in grams.'},
    },
    'required': ['title', 'calories', 'protein_g', 'carbs_g', 'fat_g'],
  };

  List<AiTool> get definitions => [
        AiTool(
          name: 'save_meal_plan',
          description:
              'Save the user\'s daily meal recommendation: breakfast, lunch '
              'and dinner in one call, each with estimated calories and '
              'macros. Replaces any previous recommendation. Base the amounts '
              'on the user\'s BMI profile in the context.',
          parameters: {
            'type': 'object',
            'properties': {
              'breakfast': _mealFields,
              'lunch': _mealFields,
              'dinner': _mealFields,
            },
            'required': ['breakfast', 'lunch', 'dinner'],
          },
        ),
        AiTool(
          name: 'update_meal',
          description:
              'Change one meal of the saved recommendation (e.g. the user '
              'wants a different lunch). Only the provided fields change; '
              'provide the new nutrition values when the dish changes.',
          parameters: {
            'type': 'object',
            'properties': {
              'meal': {
                'type': 'string',
                'enum': ['breakfast', 'lunch', 'dinner'],
                'description': 'Which meal to change.',
              },
              'title': {'type': 'string'},
              'description': {'type': 'string'},
              'calories': {'type': 'integer'},
              'protein_g': {'type': 'number'},
              'carbs_g': {'type': 'number'},
              'fat_g': {'type': 'number'},
            },
            'required': ['meal'],
          },
        ),
      ];

  Future<String> execute(String name, Map<String, dynamic> args) async {
    try {
      return switch (name) {
        'save_meal_plan' => await _savePlan(args),
        'update_meal' => await _updateMeal(args),
        _ => 'Unknown tool: $name',
      };
    } catch (e) {
      return 'Tool $name failed: $e';
    }
  }

  Future<String> _savePlan(Map<String, dynamic> args) async {
    final meals = <Meal>[];
    for (final type in MealType.values) {
      final raw = args[type.name];
      if (raw is! Map) {
        return 'Cannot save: "${type.name}" is missing — provide breakfast, '
            'lunch and dinner together.';
      }
      final meal = _parseMeal(type, Map<String, dynamic>.from(raw));
      if (meal == null) {
        return 'Cannot save: "${type.name}" needs at least a title.';
      }
      meals.add(meal);
    }
    final result = await _health.replaceMeals(meals);
    return result.fold(
      (f) => 'Could not save the meal plan: ${f.message}',
      (_) => 'Saved the meal plan: '
          '${meals.map((m) => '${m.type.name} "${m.title}" '
              '(${m.calories} kcal)').join(', ')}.',
    );
  }

  Future<String> _updateMeal(Map<String, dynamic> args) async {
    final type = _parseMealType(args['meal']);
    if (type == null) {
      return 'Cannot update: "meal" must be breakfast, lunch or dinner.';
    }
    final existing = (await _health.getMeals()).valueOrNull ?? const <Meal>[];
    final current = existing.where((m) => m.type == type).firstOrNull;

    if (current == null) {
      final meal = _parseMeal(type, args);
      if (meal == null) {
        return 'There is no saved ${type.name} yet — provide at least a title '
            '(plus calories and macros) to create it.';
      }
      final result = await _health.upsertMeal(meal);
      return result.fold(
        (f) => 'Could not save the meal: ${f.message}',
        (_) => 'Saved ${type.name}: "${meal.title}" (${meal.calories} kcal).',
      );
    }

    final updated = current.copyWith(
      title: _parseString(args['title']),
      description: args.containsKey('description')
          ? () => _parseString(args['description'])
          : null,
      calories: _parseInt(args['calories']),
      proteinG: _parseDouble(args['protein_g']),
      carbsG: _parseDouble(args['carbs_g']),
      fatG: _parseDouble(args['fat_g']),
      updatedAt: _now(),
    );
    final result = await _health.upsertMeal(updated);
    return result.fold(
      (f) => 'Could not update the meal: ${f.message}',
      (_) => 'Updated ${type.name}: "${updated.title}" '
          '(${updated.calories} kcal).',
    );
  }

  Meal? _parseMeal(MealType type, Map<String, dynamic> args) {
    final title = _parseString(args['title']);
    if (title == null) return null;
    return Meal(
      type: type,
      title: title,
      description: _parseString(args['description']),
      calories: _parseInt(args['calories']) ?? 0,
      proteinG: _parseDouble(args['protein_g']) ?? 0,
      carbsG: _parseDouble(args['carbs_g']) ?? 0,
      fatG: _parseDouble(args['fat_g']) ?? 0,
      updatedAt: _now(),
    );
  }

  MealType? _parseMealType(Object? value) {
    final s = (value as String?)?.trim().toLowerCase();
    return switch (s) {
      'breakfast' => MealType.breakfast,
      'lunch' => MealType.lunch,
      'dinner' => MealType.dinner,
      _ => null,
    };
  }

  String? _parseString(Object? value) {
    final s = (value as String?)?.trim();
    return (s == null || s.isEmpty) ? null : s;
  }

  int? _parseInt(Object? value) => switch (value) {
        final int i => i,
        final double d => d.round(),
        final String s => int.tryParse(s.trim()),
        _ => null,
      };

  double? _parseDouble(Object? value) => switch (value) {
        final double d => d,
        final int i => i.toDouble(),
        final String s => double.tryParse(s.trim()),
        _ => null,
      };
}
