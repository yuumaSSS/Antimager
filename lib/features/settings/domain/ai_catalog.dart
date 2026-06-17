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
  // All entries below are text-output chat/generation models — the only kind
  // this assistant needs. Image/audio/embedding/realtime models are excluded
  // on purpose (e.g. Gemini `*-image`, OpenAI `gpt-image-*`/`dall-e-*`).
  static const Map<AiProvider, List<String>> models = {
    // Google Gemini — generativelanguage `:generateContent`. 2.5 Flash leads as
    // the cheap, fast, widely-available default; 3.5 Flash is the newest fast
    // model and 3.1 Pro the top reasoning tier.
    AiProvider.gemini: [
      'gemini-2.5-flash',
      'gemini-3.5-flash',
      'gemini-3.1-pro',
      'gemini-3.1-flash-lite',
      'gemini-3-flash',
      'gemini-3-pro-preview',
      'gemini-2.5-pro',
      'gemini-2.5-flash-lite',
      'gemini-2.0-flash',
      'gemini-2.0-flash-lite',
      'gemini-1.5-pro',
      'gemini-1.5-flash',
    ],
    // OpenAI — chat completions. gpt-4o-mini leads as a cheap, widely available
    // default; gpt-5.x / o-series require access on the user's key.
    AiProvider.openai: [
      'gpt-4o-mini',
      'gpt-5.1',
      'gpt-5',
      'gpt-5-mini',
      'gpt-5-nano',
      'o3',
      'o3-mini',
      'gpt-4.1',
      'gpt-4.1-mini',
      'gpt-4o',
      'chatgpt-4o-latest',
      'o4-mini',
      'o1',
      'o1-mini',
    ],
    // Anthropic — Messages API ids (aliases, no date suffix). claude-sonnet-4-6
    // is the best speed/intelligence balance (default); claude-fable-5 is the
    // top tier and claude-haiku-4-5 the cheapest. The 3.5 aliases stay available.
    AiProvider.anthropic: [
      'claude-sonnet-4-6',
      'claude-fable-5',
      'claude-opus-4-8',
      'claude-opus-4-7',
      'claude-opus-4-6',
      'claude-sonnet-4-5',
      'claude-opus-4-5',
      'claude-haiku-4-5',
      'claude-3-5-sonnet',
      'claude-3-5-haiku',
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
