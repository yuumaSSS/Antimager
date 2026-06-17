import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/settings_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/ai_catalog.dart';
import '../../domain/entities/api_key_entry.dart';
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

  static const _uuid = Uuid();

  /// Secure-storage slot holding the JSON-encoded [ApiKeyStore].
  static const _keysStorageKey = 'ai_api_keys';

  /// Legacy single-key slot, migrated into [_keysStorageKey] on first read.
  static const _legacyApiKeyStorageKey = 'ai_api_key';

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
  Future<Result<void>> setAiModel(String model) async {
    try {
      final store = await _loadStore();
      final active = store.active;
      if (active == null) {
        return _update(AppSettingsTableCompanion(aiModel: Value(model)));
      }
      // The model belongs to the active key, not the app globally.
      final entries = [
        for (final e in store.entries)
          if (e.id == active.id) e.copyWith(model: model) else e,
      ];
      return _persist(ApiKeyStore(entries: entries, activeId: store.activeId));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<ApiKeyStore>> getApiKeyStore() async {
    try {
      return Success(await _loadStore());
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> addApiKey({
    required String label,
    required AiProvider provider,
    required String apiKey,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const FailureResult(ValidationFailure('API key cannot be empty.'));
    }
    try {
      final store = await _loadStore();
      final trimmedLabel = label.trim();
      final entry = ApiKeyEntry(
        id: _uuid.v4(),
        label: trimmedLabel.isEmpty ? provider.label : trimmedLabel,
        provider: provider,
        key: apiKey.trim(),
        model: AiCatalog.defaultModel(provider),
      );
      // A freshly added key becomes the active one.
      return _persist(
        ApiKeyStore(entries: [...store.entries, entry], activeId: entry.id),
      );
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> updateApiKey({
    required String id,
    required String label,
    required AiProvider provider,
    required String apiKey,
  }) async {
    if (apiKey.trim().isEmpty) {
      return const FailureResult(ValidationFailure('API key cannot be empty.'));
    }
    try {
      final store = await _loadStore();
      if (!store.entries.any((e) => e.id == id)) {
        return const FailureResult(ValidationFailure('API key not found.'));
      }
      final trimmedLabel = label.trim();
      final entries = [
        for (final e in store.entries)
          if (e.id == id)
            e.copyWith(
              label: trimmedLabel.isEmpty ? provider.label : trimmedLabel,
              provider: provider,
              key: apiKey.trim(),
              // Keep the model if still valid for the (possibly new) provider.
              model: AiCatalog.isValid(provider, e.model)
                  ? e.model
                  : AiCatalog.defaultModel(provider),
            )
          else
            e,
      ];
      return _persist(ApiKeyStore(entries: entries, activeId: store.activeId));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> deleteApiKey(String id) async {
    try {
      final store = await _loadStore();
      final entries = store.entries.where((e) => e.id != id).toList();
      final activeId = store.activeId == id
          ? (entries.isEmpty ? null : entries.first.id)
          : store.activeId;
      return _persist(ApiKeyStore(entries: entries, activeId: activeId));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> selectApiKey(String id) async {
    try {
      final store = await _loadStore();
      if (!store.entries.any((e) => e.id == id)) {
        return const FailureResult(ValidationFailure('API key not found.'));
      }
      return _persist(ApiKeyStore(entries: store.entries, activeId: id));
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> clearAiCredentials() async {
    try {
      await _secureStorage.delete(key: _keysStorageKey);
      await _secureStorage.delete(key: _legacyApiKeyStorageKey);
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
      final store = await _loadStore();
      return Success(store.active?.key);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Result<bool>> hasApiKey() async {
    final key = await getApiKey();
    return key.map((value) => value != null && value.isNotEmpty);
  }

  /// Loads the saved-keys store, migrating the legacy single-key slot the first
  /// time it is encountered.
  Future<ApiKeyStore> _loadStore() async {
    final raw = await _secureStorage.read(key: _keysStorageKey);
    if (raw != null && raw.isNotEmpty) {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final entries = [
        for (final e in (map['entries'] as List<dynamic>? ?? const []))
          ApiKeyEntry.fromMap(e as Map<String, dynamic>),
      ];
      return ApiKeyStore(entries: entries, activeId: map['activeId'] as String?);
    }

    // One-time migration of the pre-multi-key single API key.
    final legacy = await _secureStorage.read(key: _legacyApiKeyStorageKey);
    if (legacy != null && legacy.isNotEmpty) {
      final row = await _dao.getSettings();
      final provider = AiProvider.fromIndex(row.aiProvider) ?? AiProvider.gemini;
      final entry = ApiKeyEntry(
        id: _uuid.v4(),
        label: provider.label,
        provider: provider,
        key: legacy,
        model: (row.aiModel != null && AiCatalog.isValid(provider, row.aiModel!))
            ? row.aiModel!
            : AiCatalog.defaultModel(provider),
      );
      final store = ApiKeyStore(entries: [entry], activeId: entry.id);
      await _writeStore(store);
      await _secureStorage.delete(key: _legacyApiKeyStorageKey);
      return store;
    }

    return const ApiKeyStore();
  }

  Future<void> _writeStore(ApiKeyStore store) async {
    await _secureStorage.write(
      key: _keysStorageKey,
      value: jsonEncode({
        'activeId': store.activeId,
        'entries': [for (final e in store.entries) e.toMap()],
      }),
    );
  }

  /// Persists [store] and syncs the active provider/model into `app_settings`
  /// so the chatbot resolution and "configured" UI stay in step.
  Future<Result<void>> _persist(ApiKeyStore store) async {
    try {
      await _writeStore(store);
      final active = store.active;
      if (active == null) {
        await _dao.updateSettings(
          const AppSettingsTableCompanion(
            aiProvider: Value(null),
            aiModel: Value(null),
          ),
        );
      } else {
        // The active key carries its own model; mirror it so the chatbot reads
        // the right one.
        final model = AiCatalog.isValid(active.provider, active.model)
            ? active.model
            : AiCatalog.defaultModel(active.provider);
        await _dao.updateSettings(
          AppSettingsTableCompanion(
            aiProvider: Value(active.provider.index),
            aiModel: Value(model),
          ),
        );
      }
      return const Success(null);
    } catch (e) {
      return FailureResult(DatabaseFailure(e.toString()));
    }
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
