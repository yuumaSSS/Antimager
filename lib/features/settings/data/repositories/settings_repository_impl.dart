import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/settings_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// Drift + secure-storage implementation of [SettingsRepository].
///
/// Non-secret preferences live in the `app_settings` table; the AI API key is
/// kept exclusively in [FlutterSecureStorage] (PRD §6.6).
class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._dao, this._secureStorage);

  final SettingsDao _dao;
  final FlutterSecureStorage _secureStorage;

  static const _apiKeyStorageKey = 'ai_api_key';

  AppSettings _toDomain(AppSettingsRow row) => AppSettings(
        language: AppLanguage.fromCode(row.languageCode),
        themeMode: AppThemeMode.fromIndex(row.themeMode),
        onboardingCompleted: row.onboardingCompleted,
        aiProvider: AiProvider.fromIndex(row.aiProvider),
        aiModel: row.aiModel,
      );

  @override
  Stream<AppSettings> watchSettings() => _dao.watchSettings().map(_toDomain);

  @override
  Future<Result<AppSettings>> getSettings() async {
    try {
      final row = await _dao.getSettings();
      return Success(_toDomain(row));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> setLanguage(AppLanguage language) =>
      _update(AppSettingsTableCompanion(languageCode: Value(language.code)));

  @override
  Future<Result<void>> setThemeMode(AppThemeMode mode) =>
      _update(AppSettingsTableCompanion(themeMode: Value(mode.index)));

  @override
  Future<Result<void>> setOnboardingCompleted(bool completed) =>
      _update(AppSettingsTableCompanion(onboardingCompleted: Value(completed)));

  @override
  Future<Result<void>> setAiConfig({
    required AiProvider provider,
    required String model,
    required String apiKey,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const FailureResult(ValidationFailure('API key cannot be empty.'));
    }
    try {
      await _secureStorage.write(key: _apiKeyStorageKey, value: apiKey.trim());
      return _update(
        AppSettingsTableCompanion(
          aiProvider: Value(provider.index),
          aiModel: Value(model),
        ),
      );
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> clearAiCredentials() async {
    try {
      await _secureStorage.delete(key: _apiKeyStorageKey);
      return _update(
        const AppSettingsTableCompanion(
          aiProvider: Value(null),
          aiModel: Value(null),
        ),
      );
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<String?>> getApiKey() async {
    try {
      return Success(await _secureStorage.read(key: _apiKeyStorageKey));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> hasApiKey() async {
    final key = await getApiKey();
    return key.map((value) => value != null && value.isNotEmpty);
  }

  Future<Result<void>> _update(AppSettingsTableCompanion changes) async {
    try {
      await _dao.updateSettings(changes);
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }
}
