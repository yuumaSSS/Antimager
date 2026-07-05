import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../chatbot/domain/entities/chat_message.dart';
import '../../../chatbot/domain/health_chat_tools.dart';
import '../../../chatbot/domain/usecases/send_chat_message.dart';
import '../../../settings/domain/entities/app_settings.dart';
import '../../../settings/domain/repositories/settings_repository.dart';
import '../entities/health_profile.dart';
import '../repositories/health_repository.dart';

/// Resolves the device's location to a coarse place name ("Bandung,
/// Indonesia"), or null when unavailable/denied — generation then proceeds
/// without it.
typedef LocalityResolver = Future<String?> Function();

/// Asks the configured AI for a fresh 3-meal recommendation sized to the
/// user's BMI profile and persists it (via [HealthChatTools]' save_meal_plan).
/// When the profile opts into location, the prompt carries the user's
/// whereabouts so dishes match the local cuisine instead of being guessed.
///
/// Runs automatically when the profile is first set or changed, and from the
/// Health tab's regenerate button. Fails with [AiNotConfiguredFailure] when no
/// provider/model/key is set and [ValidationFailure] when there is no profile.
class GenerateMealPlan {
  GenerateMealPlan({
    required SettingsRepository settingsRepository,
    required HealthRepository healthRepository,
    required AiChatServiceResolver resolveService,
    required HealthChatTools healthTools,
    LocalityResolver? resolveLocality,
    DateTime Function()? now,
  })  : _settings = settingsRepository,
        _health = healthRepository,
        _resolve = resolveService,
        _tools = healthTools,
        _locality = resolveLocality,
        _now = now ?? DateTime.now;

  final SettingsRepository _settings;
  final HealthRepository _health;
  final AiChatServiceResolver _resolve;
  final HealthChatTools _tools;
  final LocalityResolver? _locality;
  final DateTime Function() _now;

  static const _languageNames = {
    AppLanguage.english: 'English',
    AppLanguage.indonesian: 'Indonesian',
    AppLanguage.mandarin: 'Chinese',
    AppLanguage.japanese: 'Japanese',
    AppLanguage.arabic: 'Arabic',
  };

  Future<Result<void>> call() async {
    final settingsResult = await _settings.getSettings();
    if (settingsResult case FailureResult(:final failure)) {
      return FailureResult(failure);
    }
    final settings = (settingsResult as Success<AppSettings>).value;

    final model = settings.aiModel;
    final service = _resolve();
    if (settings.aiProvider == null ||
        model == null ||
        model.isEmpty ||
        service == null) {
      return const FailureResult(AiNotConfiguredFailure());
    }
    final apiKey = (await _settings.getApiKey()).valueOrNull;
    if (apiKey == null || apiKey.isEmpty) {
      return const FailureResult(AiNotConfiguredFailure());
    }

    final profile = (await _health.getProfile()).valueOrNull;
    if (profile == null) {
      return const FailureResult(
        ValidationFailure('Set the BMI profile first.'),
      );
    }

    final locality = profile.useLocation && _locality != null
        ? await _locality()
        : null;

    final startedAt = _now();
    try {
      await service.sendMessage(
        model: model,
        apiKey: apiKey,
        systemContext: _prompt(profile, settings.language, locality),
        history: [
          ChatMessage(
            role: ChatRole.user,
            content: 'Create my daily meal recommendation now.',
            timestamp: startedAt,
          ),
        ],
        tools: _tools.definitions,
        onToolCall: _tools.execute,
      );
    } on NetworkException catch (e) {
      return FailureResult(NetworkFailure(e.message));
    } on AiProviderException catch (e) {
      return FailureResult(AiProviderFailure(e.message));
    } catch (e) {
      return FailureResult(AiProviderFailure(e.toString()));
    }

    // The plan only counts as generated if the model actually saved it.
    // Compare at whole-second granularity: Drift persists DateTime as unix
    // seconds, so a stored timestamp can read back fractionally earlier than
    // the in-memory startedAt.
    final threshold = DateTime.fromMillisecondsSinceEpoch(
      startedAt.millisecondsSinceEpoch ~/ 1000 * 1000,
    );
    final meals = (await _health.getMeals()).valueOrNull ?? const [];
    final saved = meals.length == 3 &&
        meals.every((m) => !m.updatedAt.isBefore(threshold));
    if (!saved) {
      return const FailureResult(
        AiProviderFailure('The AI did not produce a meal plan. Try again.'),
      );
    }
    return const Success(null);
  }

  String _prompt(HealthProfile profile, AppLanguage language, String? locality) {
    final bmi = profile.bmi.toStringAsFixed(1);
    final localNote = locality == null
        ? ''
        : 'The user lives around $locality — pick dishes commonly eaten and '
            'easily found there rather than generic international food. ';
    return 'You are a nutrition assistant inside the Antimager app. '
        'The user\'s body profile: gender ${profile.gender.name}, height '
        '${profile.heightCm.toStringAsFixed(0)} cm, weight '
        '${profile.weightKg.toStringAsFixed(1)} kg, BMI $bmi '
        '(${profile.category.name}).\n\n'
        'Design one day of eating — breakfast, lunch and dinner — with a '
        'sensible total calorie target for this profile (maintenance for a '
        'normal BMI, a moderate deficit for overweight/obese, a surplus for '
        'underweight). ${localNote}Prefer simple, affordable, commonly '
        'available dishes. For each meal estimate calories (kcal), protein, '
        'carbs and fat in grams.\n\n'
        'You MUST save the result by calling the save_meal_plan tool exactly '
        'once with all three meals. Write the meal titles and descriptions in '
        '${_languageNames[language]}. After the tool call, reply with a '
        'single short sentence.';
  }
}
