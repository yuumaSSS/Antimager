import 'package:antimager/features/settings/domain/ai_catalog.dart';
import 'package:antimager/features/settings/domain/entities/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiCatalog', () {
    const disallowedTokens = [
      'image',
      'imagen',
      'dall-e',
      'veo',
      'sora',
      'audio',
      'realtime',
      'live',
      'tts',
      'whisper',
      'embed',
      'cyber',
    ];

    test('every provider has a non-empty, unique list with a valid default', () {
      for (final provider in AiProvider.values) {
        final models = AiCatalog.modelsFor(provider);
        expect(models, isNotEmpty, reason: 'No models for $provider');
        expect(models.toSet().length, models.length,
            reason: 'Duplicate model ids for $provider');
        final def = AiCatalog.defaultModel(provider);
        expect(def, models.first);
        expect(AiCatalog.isValid(provider, def), isTrue);
      }
    });

    test('contains only text/chat models suitable for app assistant work', () {
      for (final provider in AiProvider.values) {
        for (final model in AiCatalog.modelsFor(provider)) {
          final lower = model.toLowerCase();
          for (final token in disallowedTokens) {
            expect(
              lower.contains(token),
              isFalse,
              reason: '$model ($provider) appears to be a non-chat model ($token)',
            );
          }
        }
      }
    });
  });
}
