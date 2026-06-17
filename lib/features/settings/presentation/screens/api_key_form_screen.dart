import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/depth_button.dart';
import '../../../../shared/widgets/glass.dart';
import '../../../chatbot/domain/entities/chat_message.dart';
import '../../../chatbot/presentation/providers/chatbot_providers.dart';
import '../../domain/ai_catalog.dart';
import '../../domain/entities/api_key_entry.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';

/// Add a new API key, or edit an existing one ([existing] non-null).
///
/// Collects a label, provider, and the secret key. The key goes to secure
/// storage; saving makes (or keeps) it the active key.
class ApiKeyFormScreen extends ConsumerStatefulWidget {
  const ApiKeyFormScreen({super.key, this.existing});

  final ApiKeyEntry? existing;

  @override
  ConsumerState<ApiKeyFormScreen> createState() => _ApiKeyFormScreenState();
}

class _ApiKeyFormScreenState extends ConsumerState<ApiKeyFormScreen> {
  late final TextEditingController _label;
  late final TextEditingController _key;
  late AiProvider _provider;
  bool _obscure = true;
  bool _saving = false;
  bool _testing = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _label = TextEditingController(text: existing?.label ?? '');
    _key = TextEditingController(text: existing?.key ?? '');
    _provider = existing?.provider ?? AiProvider.gemini;
  }

  @override
  void dispose() {
    _label.dispose();
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    return Scaffold(
      appBar: glassAppBar(
        title: Text(_isEdit ? l.editApiKey : l.addApiKey),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(l.apiKeyLabel, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _label,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                hintText: l.apiKeyLabelHint,
                prefixIcon: const Icon(Icons.label_outline_rounded),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(l.provider, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<AiProvider>(
              initialValue: _provider,
              items: [
                for (final p in AiProvider.values)
                  DropdownMenuItem(value: p, child: Text(p.label)),
              ],
              onChanged: (p) =>
                  p == null ? null : setState(() => _provider = p),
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
              label: _testing ? l.testingConnection : l.testConnection,
              icon: Icons.wifi_tethering_rounded,
              color: theme.colorScheme.surfaceContainerHighest,
              foregroundColor: theme.colorScheme.onSurface,
              onPressed: (_testing || _saving) ? null : _test,
            ),
            const SizedBox(height: AppSpacing.md),
            DepthButton(
              label: l.save,
              onPressed: (_saving || _testing) ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  /// Validates the entered key by making one minimal call to the selected
  /// provider. Independent of [_save] so a key can still be saved offline.
  Future<void> _test() async {
    final l = AppLocalizations.of(context);
    final key = _key.text.trim();
    if (key.isEmpty) {
      showGlassSnackBar(context, l.enterApiKey, kind: GlassSnackKind.error);
      return;
    }
    setState(() => _testing = true);
    final service =
        aiChatServiceFor(_provider, ref.read(httpClientProvider));
    String? error;
    try {
      await service.sendMessage(
        model: AiCatalog.defaultModel(_provider),
        apiKey: key,
        systemContext: 'Connection test. Reply with the single word: OK.',
        history: [
          ChatMessage(
            role: ChatRole.user,
            content: 'ping',
            timestamp: DateTime.now(),
          ),
        ],
      );
    } on NetworkException catch (e) {
      error = e.message;
    } on AiProviderException catch (e) {
      error = e.message;
    } catch (e) {
      error = e.toString();
    }
    if (!mounted) return;
    setState(() => _testing = false);
    if (error == null) {
      showGlassSnackBar(context, l.apiKeyValid, kind: GlassSnackKind.success);
    } else {
      showGlassSnackBar(context, error, kind: GlassSnackKind.error);
    }
  }

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    if (_key.text.trim().isEmpty) {
      showGlassSnackBar(context, l.enterApiKey, kind: GlassSnackKind.error);
      return;
    }
    setState(() => _saving = true);
    final repo = ref.read(settingsRepositoryProvider);
    final result = _isEdit
        ? await repo.updateApiKey(
            id: widget.existing!.id,
            label: _label.text,
            provider: _provider,
            apiKey: _key.text,
          )
        : await repo.addApiKey(
            label: _label.text,
            provider: _provider,
            apiKey: _key.text,
          );
    if (!mounted) return;
    setState(() => _saving = false);
    result.fold(
      (failure) =>
          showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error),
      (_) {
        ref.invalidate(apiKeyStoreProvider);
        showGlassSnackBar(context, l.apiKeySaved, kind: GlassSnackKind.success);
        Navigator.of(context).pop();
      },
    );
  }
}
