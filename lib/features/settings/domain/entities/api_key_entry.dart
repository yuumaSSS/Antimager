import '../ai_catalog.dart';
import 'app_settings.dart';

/// A single saved AI API key, identified by a stable [id] and labelled by the
/// user. Each key remembers its own [provider] and [model] selection. The
/// secret [key] lives only in secure storage (PRD §6.6); this value object is
/// the in-memory representation.
class ApiKeyEntry {
  const ApiKeyEntry({
    required this.id,
    required this.label,
    required this.provider,
    required this.key,
    required this.model,
  });

  final String id;
  final String label;
  final AiProvider provider;
  final String key;

  /// The model id used with this key (always valid for [provider]).
  final String model;

  ApiKeyEntry copyWith({
    String? label,
    AiProvider? provider,
    String? key,
    String? model,
  }) =>
      ApiKeyEntry(
        id: id,
        label: label ?? this.label,
        provider: provider ?? this.provider,
        key: key ?? this.key,
        model: model ?? this.model,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'label': label,
        'provider': provider.index,
        'key': key,
        'model': model,
      };

  factory ApiKeyEntry.fromMap(Map<String, dynamic> map) {
    final provider =
        AiProvider.fromIndex(map['provider'] as int?) ?? AiProvider.gemini;
    final stored = map['model'] as String?;
    return ApiKeyEntry(
      id: map['id'] as String,
      label: (map['label'] as String?) ?? '',
      provider: provider,
      key: (map['key'] as String?) ?? '',
      model: (stored != null && AiCatalog.isValid(provider, stored))
          ? stored
          : AiCatalog.defaultModel(provider),
    );
  }
}

/// The collection of saved API keys plus the id of the one currently in use.
class ApiKeyStore {
  const ApiKeyStore({this.entries = const [], this.activeId});

  final List<ApiKeyEntry> entries;
  final String? activeId;

  /// The currently selected key, or null when none is active.
  ApiKeyEntry? get active {
    for (final e in entries) {
      if (e.id == activeId) return e;
    }
    return null;
  }
}
