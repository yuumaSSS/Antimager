import 'package:antimager/core/database/app_database.dart';
import 'package:antimager/core/error/failures.dart';
import 'package:antimager/core/utils/result.dart';
import 'package:antimager/features/chatbot/domain/entities/ai_tool.dart';
import 'package:antimager/features/chatbot/domain/entities/chat_message.dart';
import 'package:antimager/features/chatbot/domain/health_chat_tools.dart';
import 'package:antimager/features/chatbot/domain/services/ai_chat_service.dart';
import 'package:antimager/features/health/data/repositories/health_repository_impl.dart';
import 'package:antimager/features/health/domain/entities/health_profile.dart';
import 'package:antimager/features/health/domain/repositories/health_repository.dart';
import 'package:antimager/features/health/domain/usecases/generate_meal_plan.dart';
import 'package:antimager/features/settings/domain/entities/app_settings.dart';
import 'package:antimager/features/settings/domain/repositories/settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeSettings implements SettingsRepository {
  _FakeSettings({this.configured = true});

  final bool configured;

  @override
  Future<Result<AppSettings>> getSettings() async => Success(
        configured
            ? const AppSettings(
                aiProvider: AiProvider.gemini,
                aiModel: 'gemini-test',
                language: AppLanguage.indonesian,
              )
            : const AppSettings(),
      );

  @override
  Future<Result<String?>> getApiKey() async =>
      Success(configured ? 'key-123' : null);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}

/// Pretends to be the AI: either calls save_meal_plan via [onToolCall] like a
/// well-behaved model, or just replies with text without saving anything.
class _FakeAiService implements AiChatService {
  _FakeAiService({required this.callsTool});

  final bool callsTool;
  String? seenContext;

  @override
  Future<String> sendMessage({
    required String model,
    required String apiKey,
    required String systemContext,
    required List<ChatMessage> history,
    List<AiTool> tools = const [],
    ToolExecutor? onToolCall,
  }) async {
    seenContext = systemContext;
    if (callsTool) {
      Map<String, dynamic> meal(String title) => {
            'title': title,
            'calories': 400,
            'protein_g': 20,
            'carbs_g': 50,
            'fat_g': 12,
          };
      await onToolCall!('save_meal_plan', {
        'breakfast': meal('Bubur ayam'),
        'lunch': meal('Nasi campur'),
        'dinner': meal('Sup ikan'),
      });
    }
    return 'Done!';
  }
}

void main() {
  late AppDatabase db;
  late HealthRepository health;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    health = HealthRepositoryImpl(db.healthDao);
  });

  tearDown(() => db.close());

  Future<void> seedProfile({bool useLocation = false}) async {
    final result = await health.saveProfile(
      HealthProfile(
        gender: Gender.female,
        heightCm: 165,
        weightKg: 60,
        useLocation: useLocation,
        updatedAt: DateTime(2026, 7, 1),
      ),
    );
    expect(result.isSuccess, isTrue);
  }

  GenerateMealPlan usecase(
    AiChatService? service, {
    bool configured = true,
    LocalityResolver? resolveLocality,
  }) {
    return GenerateMealPlan(
      settingsRepository: _FakeSettings(configured: configured),
      healthRepository: health,
      resolveService: () => service,
      healthTools: HealthChatTools(healthRepository: health),
      resolveLocality: resolveLocality,
    );
  }

  test('saves the plan the model produces and succeeds', () async {
    await seedProfile();
    final service = _FakeAiService(callsTool: true);

    final result = await usecase(service).call();

    expect(result.isSuccess, isTrue);
    final meals = await health.watchMeals().first;
    expect(meals, hasLength(3));
    expect(meals.first.title, 'Bubur ayam');
    // The prompt carries the profile and the app language for the dish names.
    expect(service.seenContext, contains('165'));
    expect(service.seenContext, contains('Indonesian'));
  });

  test('carries the resolved locality in the prompt when opted in', () async {
    await seedProfile(useLocation: true);
    final service = _FakeAiService(callsTool: true);

    final result = await usecase(
      service,
      resolveLocality: () async => 'Bandung, Jawa Barat, Indonesia',
    ).call();

    expect(result.isSuccess, isTrue);
    expect(service.seenContext, contains('Bandung'));
  });

  test('skips the locality resolver when the profile opts out', () async {
    await seedProfile();
    final service = _FakeAiService(callsTool: true);
    var resolved = false;

    final result = await usecase(
      service,
      resolveLocality: () async {
        resolved = true;
        return 'Bandung';
      },
    ).call();

    expect(result.isSuccess, isTrue);
    expect(resolved, isFalse);
    expect(service.seenContext, isNot(contains('Bandung')));
  });

  test('generates without location when the resolver comes up empty', () async {
    await seedProfile(useLocation: true);
    final service = _FakeAiService(callsTool: true);

    final result =
        await usecase(service, resolveLocality: () async => null).call();

    expect(result.isSuccess, isTrue);
    expect(service.seenContext, contains('165'));
  });

  test('fails when the model never saves a plan', () async {
    await seedProfile();

    final result = await usecase(_FakeAiService(callsTool: false)).call();

    expect(result.isFailure, isTrue);
    expect((result as FailureResult).failure, isA<AiProviderFailure>());
    expect(await health.watchMeals().first, isEmpty);
  });

  test('fails with AiNotConfiguredFailure when no provider is set', () async {
    await seedProfile();

    final result =
        await usecase(null, configured: false).call();

    expect((result as FailureResult).failure, isA<AiNotConfiguredFailure>());
  });

  test('fails with ValidationFailure when no BMI profile exists', () async {
    final result = await usecase(_FakeAiService(callsTool: true)).call();

    expect((result as FailureResult).failure, isA<ValidationFailure>());
  });
}
