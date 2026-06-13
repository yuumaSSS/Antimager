import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../domain/ai_catalog.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';

/// Configure the AI coach: provider, model, and API key (PRD §6.5, §6.6).
///
/// Provider and model are persisted in the database; the API key goes to secure
/// storage and is never pre-filled. Providers are called directly on-device.
class ApiKeyScreen extends ConsumerStatefulWidget {
  const ApiKeyScreen({super.key});

  @override
  ConsumerState<ApiKeyScreen> createState() => _ApiKeyScreenState();
}

class _ApiKeyScreenState extends ConsumerState<ApiKeyScreen> {
  late final TextEditingController _key;
  AiProvider _provider = AiProvider.gemini;
  late String _model;
  bool _obscure = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider).valueOrNull;
    _provider = settings?.aiProvider ?? AiProvider.gemini;
    _model = (settings?.aiModel != null &&
            AiCatalog.isValid(_provider, settings!.aiModel!))
        ? settings.aiModel!
        : AiCatalog.defaultModel(_provider);
    _key = TextEditingController();
  }

  @override
  void dispose() {
    _key.dispose();
    super.dispose();
  }

  void _onProviderChanged(AiProvider provider) {
    setState(() {
      _provider = provider;
      // Reset to a valid model for the new provider.
      if (!AiCatalog.isValid(provider, _model)) {
        _model = AiCatalog.defaultModel(provider);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final configured =
        ref.watch(settingsProvider).valueOrNull?.aiProvider != null;
    final models = AiCatalog.modelsFor(_provider);

    return Scaffold(
      appBar: glassAppBar(title: const Text('AI Coach')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Provider', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<AiProvider>(
              initialValue: _provider,
              items: [
                for (final p in AiProvider.values)
                  DropdownMenuItem(value: p, child: Text(p.label)),
              ],
              onChanged: (p) => p == null ? null : _onProviderChanged(p),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Model', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String>(
              initialValue: models.contains(_model) ? _model : models.first,
              items: [
                for (final m in models)
                  DropdownMenuItem(value: m, child: Text(m)),
              ],
              onChanged: (m) => setState(() => _model = m ?? models.first),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('API key', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _key,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                hintText: 'Paste your secret key',
                prefixIcon: const Icon(Icons.key_rounded),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Your key is stored encrypted on this device, sent to your backend '
              'per request, and forwarded only to the provider you choose.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            DepthButton(
              label: 'Save',
              onPressed: _saving ? null : _save,
            ),
            if (configured) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                onPressed: _saving ? null : _clear,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Remove AI configuration'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (_key.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter an API key')),
      );
      return;
    }
    setState(() => _saving = true);
    final result = await ref.read(settingsRepositoryProvider).setAiConfig(
          provider: _provider,
          model: _model,
          apiKey: _key.text.trim(),
        );
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (failure) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      ),
      (_) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('AI coach configured')),
        );
        Navigator.of(context).pop();
      },
    );
  }

  Future<void> _clear() async {
    setState(() => _saving = true);
    await ref.read(settingsRepositoryProvider).clearAiCredentials();
    if (!mounted) return;
    setState(() => _saving = false);
    _key.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('AI configuration removed')),
    );
  }
}
