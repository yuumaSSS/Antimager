import 'entities/app_settings.dart';

/// Curated list of selectable models per provider for the Settings dropdown
/// (PRD §6.5/§6.6).
///
/// These are sensible, up-to-date-ish defaults — model line-ups change often,
/// so treat this as a list to update rather than an exhaustive source of truth.
/// A model id only works if the user's API key has access to it.
class AiCatalog {
  AiCatalog._();

  // Model ids are sent directly to each provider's REST API (on-device, no
  // backend). The first entry per provider is the default; "lite"/mini/nano/
  // haiku variants are the cheaper, faster options. A given model only works if
  // the user's API key has access to it.
  static const Map<AiProvider, List<String>> models = {
    // Google Gemini — generativelanguage `:generateContent`.
    AiProvider.gemini: [
      'gemini-2.5-flash',
      'gemini-2.5-pro',
      'gemini-2.5-flash-lite',
      'gemini-2.0-flash',
      'gemini-2.0-flash-lite',
      'gemini-1.5-pro',
      'gemini-1.5-flash',
      'gemini-1.5-flash-8b',
    ],
    // OpenAI — chat completions. gpt-4o-mini leads as a cheap, widely available
    // default; gpt-5* require access on the user's key.
    AiProvider.openai: [
      'gpt-4o-mini',
      'gpt-5.1',
      'gpt-5',
      'gpt-5-mini',
      'gpt-5-nano',
      'gpt-4.5',
      'gpt-4o',
      'o4-mini',
      'o3-mini',
    ],
    // Anthropic — Messages API ids (aliases, no date suffix). The 3.x line is
    // retired.
    AiProvider.anthropic: [
      'claude-sonnet-4-6',
      'claude-haiku-4-5',
      'claude-opus-4-8',
      'claude-sonnet-4-5',
      'claude-opus-4-5',
    ],
  };

  /// All models offered for [provider].
  static List<String> modelsFor(AiProvider provider) =>
      models[provider] ?? const [];

  /// The default model for [provider] (the first in the list).
  static String defaultModel(AiProvider provider) =>
      modelsFor(provider).first;

  /// Whether [model] is a known model for [provider].
  static bool isValid(AiProvider provider, String model) =>
      modelsFor(provider).contains(model);
}
