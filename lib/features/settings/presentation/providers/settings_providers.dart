import 'package:flutter/material.dart' show Locale, ThemeMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/providers/core_providers.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/entities/api_key_entry.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/repositories/settings_repository.dart';

/// The settings repository, wired to the database and secure storage.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(databaseProvider);
  return SettingsRepositoryImpl(
    db.settingsDao,
    ref.watch(secureStorageProvider),
  );
});

/// Live stream of app settings.
final settingsProvider = StreamProvider<AppSettings>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

/// Saved API keys and the active selection. Secure storage isn't reactive, so
/// invalidate this provider after mutating keys to refresh the UI.
final apiKeyStoreProvider = FutureProvider.autoDispose<ApiKeyStore>((ref) async {
  final result = await ref.watch(settingsRepositoryProvider).getApiKeyStore();
  return result.valueOrNull ?? const ApiKeyStore();
});

/// Current theme mode mapped to Flutter's [ThemeMode] for `MaterialApp`.
final themeModeProvider = Provider<ThemeMode>((ref) {
  final mode = ref.watch(settingsProvider).valueOrNull?.themeMode;
  return switch (mode) {
    AppThemeMode.light => ThemeMode.light,
    AppThemeMode.dark => ThemeMode.dark,
    _ => ThemeMode.system,
  };
});

/// Current UI locale derived from the selected language (null → system).
final localeProvider = Provider<Locale?>((ref) {
  final lang = ref.watch(settingsProvider).valueOrNull?.language;
  return lang == null ? null : Locale(lang.code);
});

/// Whether onboarding still needs to be shown (PRD §6.7).
final onboardingCompletedProvider = Provider<bool>((ref) {
  return ref.watch(settingsProvider).valueOrNull?.onboardingCompleted ?? false;
});
