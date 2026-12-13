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
  // backend). The first entry per provider is the default; lite/luna/haiku
  // variants are the cheaper, faster options. A given model only works if the
  // user's API key has access to it.
  // All entries below are text-output chat & tool-calling models — the only
  // kind Antimager's assistant and meal-plan generator need. Image, video,
  // audio/realtime/live, TTS, embedding, and restricted specialty models are
  // excluded on purpose (e.g. Gemini `*-image`/`*-live`, OpenAI `gpt-image-*`/
  // `gpt-audio-*`/`gpt-realtime-*`/`*-cyber`).
  static const Map<AiProvider, List<String>> models = {
    // Google Gemini — generativelanguage `:generateContent`.
    // gemini-3.8-flash leads as the fast, widely-available GA workhorse; the
    // Gemini 4 family (hydrogen/neon/carbon) provides newer agentic & frontier
    // reasoning tiers, and flash-lite variants offer lowest-cost throughput.
    AiProvider.gemini: [
      'gemini-3.8-flash',
      'gemini-4-hydrogen',
      'gemini-4-neon',
      'gemini-4-carbon',
      'gemini-3.6-flash',
      'gemini-3.5-flash-lite',
      'gemini-3.1-pro-preview',
      'gemini-2.5-flash-lite',
    ],
    // OpenAI — Chat Completions (`/v1/chat/completions`).
    // Active GPT-6 text/chat tiers: gpt-6-luna leads as the cheap, fast default
    // (official replacement for retired gpt-4o-mini / gpt-5-nano), stepping up
    // through terra, sol, and flagship astra.
    AiProvider.openai: [
      'gpt-6-luna',
      'gpt-6.1-terra',
      'gpt-6.2-sol',
      'gpt-6.3-astra',
    ],
    // Anthropic — Messages API (`/v1/messages`, dateless aliases).
    // claude-sonnet-5-5 leads for the best speed/intelligence balance;
    // claude-haiku-5-5 is fastest/cheapest, claude-opus-5-5 & claude-fable-5-2
    // cover heavy reasoning, and active Claude 4.x models remain selectable.
    AiProvider.anthropic: [
      'claude-sonnet-5-5',
      'claude-haiku-5-5',
      'claude-opus-5-5',
      'claude-fable-5-2',
      'claude-sonnet-4-6',
      'claude-haiku-4-5',
      'claude-opus-4-8',
      'claude-opus-4-7',
      'claude-opus-4-6',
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
