/// Theme preference (PRD §8 — system default + manual toggle).
enum AppThemeMode {
  system,
  light,
  dark;

  static AppThemeMode fromIndex(int index) =>
      (index >= 0 && index < AppThemeMode.values.length)
          ? AppThemeMode.values[index]
          : AppThemeMode.system;
}

/// Supported UI languages (PRD §2).
///
/// [code] is the locale/language code, persisted in the database and used to
/// pick the matching `AppLocalizations`.
enum AppLanguage {
  english('en'),
  indonesian('id'),
  mandarin('zh'),
  japanese('ja'),
  arabic('ar');

  const AppLanguage(this.code);

  final String code;

  static AppLanguage fromCode(String code) => AppLanguage.values.firstWhere(
        (l) => l.code == code,
        orElse: () => AppLanguage.english,
      );
}

/// AI chatbot providers called directly on-device (PRD §6.5, §6.6).
///
/// The enum index is persisted, so entries must only be appended, never
/// reordered. Each maps to a concrete `AiChatService` implementation.
enum AiProvider {
  gemini('Google Gemini'),
  openai('OpenAI'),
  anthropic('Anthropic (Claude)');

  const AiProvider(this.label);

  final String label;

  static AiProvider? fromIndex(int? index) =>
      (index != null && index >= 0 && index < AiProvider.values.length)
          ? AiProvider.values[index]
          : null;
}

/// Non-secret user preferences (PRD §7 Settings).
///
/// The AI API key is intentionally absent here — it is held only in secure
/// storage and never travels with this value object.
class AppSettings {
  const AppSettings({
    this.language = AppLanguage.english,
    this.themeMode = AppThemeMode.system,
    this.onboardingCompleted = false,
    this.aiProvider,
    this.aiModel,
  });

  final AppLanguage language;
  final AppThemeMode themeMode;
  final bool onboardingCompleted;
  final AiProvider? aiProvider;

  /// Selected model id for [aiProvider] (e.g. 'gemini-2.5-flash').
  final String? aiModel;

  AppSettings copyWith({
    AppLanguage? language,
    AppThemeMode? themeMode,
    bool? onboardingCompleted,
    AiProvider? Function()? aiProvider,
    String? Function()? aiModel,
  }) {
    return AppSettings(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      aiProvider: aiProvider != null ? aiProvider() : this.aiProvider,
      aiModel: aiModel != null ? aiModel() : this.aiModel,
    );
  }
}
