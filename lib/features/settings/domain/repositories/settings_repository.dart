import '../../../../core/utils/result.dart';
import '../entities/app_settings.dart';

/// Contract for app preferences and the (secret) AI API key (PRD §6.6, §7).
abstract interface class SettingsRepository {
  /// Streams the current settings.
  Stream<AppSettings> watchSettings();

  Future<Result<AppSettings>> getSettings();

  Future<Result<void>> setLanguage(AppLanguage language);

  Future<Result<void>> setThemeMode(AppThemeMode mode);

  Future<Result<void>> setOnboardingCompleted(bool completed);

  /// Persists the AI configuration: provider and model go to the database; the
  /// API key goes to secure storage (PRD §6.6). The backend URL is a fixed
  /// build-time constant, not a user setting.
  Future<Result<void>> setAiConfig({
    required AiProvider provider,
    required String model,
    required String apiKey,
  });

  /// Clears the stored API key and AI provider/model/backend selection.
  Future<Result<void>> clearAiCredentials();

  /// Reads the stored API key from secure storage, or null if unset.
  Future<Result<String?>> getApiKey();

  /// Whether an API key is currently configured.
  Future<Result<bool>> hasApiKey();
}
