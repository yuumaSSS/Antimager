import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../domain/ai_catalog.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';

/// Configure the AI assistant: provider, model, and API key (PRD §6.5, §6.6).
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
    final l = AppLocalizations.of(context);
    final configured =
        ref.watch(settingsProvider).valueOrNull?.aiProvider != null;
    final models = AiCatalog.modelsFor(_provider);

    return Scaffold(
      appBar: glassAppBar(title: Text(l.aiCoach)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(l.provider, style: theme.textTheme.titleMedium),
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
            Text(l.model, style: theme.textTheme.titleMedium),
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
            Text(l.apiKey, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _key,
              obscureText: _obscure,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                hintText: l.apiKeyHint,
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
              l.apiKeyNote,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            DepthButton(
              label: l.save,
              onPressed: _saving ? null : _save,
            ),
            if (configured) ...[
              const SizedBox(height: AppSpacing.md),
              TextButton.icon(
                onPressed: _saving ? null : _clear,
                icon: const Icon(Icons.delete_outline_rounded),
                label: Text(l.removeAiConfig),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (_key.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l.enterApiKey)),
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
          SnackBar(content: Text(l.aiConfiguredToast)),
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
      SnackBar(content: Text(AppLocalizations.of(context).aiConfigRemoved)),
    );
  }
}
