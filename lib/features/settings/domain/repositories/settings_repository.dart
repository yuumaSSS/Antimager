import '../../../../core/utils/result.dart';
import '../entities/api_key_entry.dart';
import '../entities/app_settings.dart';

/// Contract for app preferences and the (secret) AI API key (PRD §6.6, §7).
abstract interface class SettingsRepository {
  /// Streams the current settings.
  Stream<AppSettings> watchSettings();

  Future<Result<AppSettings>> getSettings();

  Future<Result<void>> setLanguage(AppLanguage language);

  Future<Result<void>> setThemeMode(AppThemeMode mode);

  Future<Result<void>> setOnboardingCompleted(bool completed);

  /// Sets the model id used with the currently active API key's provider.
  Future<Result<void>> setAiModel(String model);

  /// All saved API keys plus which one is active (PRD §6.6).
  Future<Result<ApiKeyStore>> getApiKeyStore();

  /// Saves a new API key and makes it the active one.
  Future<Result<void>> addApiKey({
    required String label,
    required AiProvider provider,
    required String apiKey,
  });

  /// Edits an existing saved API key in place (keeping its id).
  Future<Result<void>> updateApiKey({
    required String id,
    required String label,
    required AiProvider provider,
    required String apiKey,
  });

  /// Removes a saved API key; if it was active another is activated (or none).
  Future<Result<void>> deleteApiKey(String id);

  /// Makes the saved key with [id] the active one (switches provider/model).
  Future<Result<void>> selectApiKey(String id);

  /// Clears every saved API key and the AI provider/model selection.
  Future<Result<void>> clearAiCredentials();

  /// Reads the active API key from secure storage, or null if none is active.
  Future<Result<String?>> getApiKey();

  /// Whether an API key is currently active.
  Future<Result<bool>> hasApiKey();
}
