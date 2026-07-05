import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/features/chatbot/domain/health_chat_tools.dart';
import 'package:antimager/features/health/data/repositories/health_repository_impl.dart';
import 'package:antimager/features/health/domain/entities/meal.dart';
import 'package:antimager/features/health/domain/repositories/health_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late HealthRepository health;
  late HealthChatTools tools;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    health = HealthRepositoryImpl(db.healthDao);
    tools = HealthChatTools(healthRepository: health);
  });

  tearDown(() => db.close());

  Future<List<Meal>> meals() => health.watchMeals().first;

  Map<String, dynamic> meal(String title, int kcal) => {
        'title': title,
        'description': 'desc of $title',
        'calories': kcal,
        'protein_g': 20,
        'carbs_g': 50.5,
        'fat_g': 10,
      };

  test('save_meal_plan stores all three meals', () async {
    final msg = await tools.execute('save_meal_plan', {
      'breakfast': meal('Oatmeal', 350),
      'lunch': meal('Chicken rice', 550),
      'dinner': meal('Fish soup', 450),
    });
    expect(msg, contains('Saved the meal plan'));

    final saved = await meals();
    expect(saved, hasLength(3));
    expect(saved[0].type, MealType.breakfast);
    expect(saved[0].title, 'Oatmeal');
    expect(saved[0].calories, 350);
    expect(saved[1].carbsG, 50.5);
    expect(saved[2].type, MealType.dinner);
  });

  test('save_meal_plan replaces the previous plan', () async {
    await tools.execute('save_meal_plan', {
      'breakfast': meal('Old breakfast', 300),
      'lunch': meal('Old lunch', 500),
      'dinner': meal('Old dinner', 400),
    });
    await tools.execute('save_meal_plan', {
      'breakfast': meal('New breakfast', 320),
      'lunch': meal('New lunch', 520),
      'dinner': meal('New dinner', 420),
    });

    final saved = await meals();
    expect(saved, hasLength(3));
    expect(saved.map((m) => m.title), everyElement(startsWith('New')));
  });

  test('save_meal_plan rejects a missing meal without writing anything',
      () async {
    final msg = await tools.execute('save_meal_plan', {
      'breakfast': meal('Oatmeal', 350),
      'lunch': meal('Chicken rice', 550),
    });
    expect(msg, contains('dinner'));
    expect(await meals(), isEmpty);
  });

  test('update_meal changes only the provided fields', () async {
    await tools.execute('save_meal_plan', {
      'breakfast': meal('Oatmeal', 350),
      'lunch': meal('Chicken rice', 550),
      'dinner': meal('Fish soup', 450),
    });

    final msg = await tools.execute('update_meal', {
      'meal': 'lunch',
      'title': 'Gado-gado',
      'calories': 480,
    });
    expect(msg, contains('Gado-gado'));

    final lunch =
        (await meals()).firstWhere((m) => m.type == MealType.lunch);
    expect(lunch.title, 'Gado-gado');
    expect(lunch.calories, 480);
    expect(lunch.proteinG, 20); // unchanged
    final breakfast =
        (await meals()).firstWhere((m) => m.type == MealType.breakfast);
    expect(breakfast.title, 'Oatmeal'); // untouched
  });

  test('update_meal can create a missing meal when given a full one',
      () async {
    final refused = await tools.execute('update_meal', {'meal': 'dinner'});
    expect(refused, contains('no saved dinner'));
    expect(await meals(), isEmpty);

    final msg = await tools.execute('update_meal', {
      'meal': 'dinner',
      ...meal('Fish soup', 450),
    });
    expect(msg, contains('Fish soup'));
    expect((await meals()).single.type, MealType.dinner);
  });

  test('update_meal rejects an unknown meal name', () async {
    final msg = await tools.execute('update_meal', {'meal': 'brunch'});
    expect(msg, contains('breakfast, lunch or dinner'));
  });
}
