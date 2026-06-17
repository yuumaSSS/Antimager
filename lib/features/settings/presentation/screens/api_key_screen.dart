import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/glass.dart';
import '../../domain/ai_catalog.dart';
import '../../domain/entities/api_key_entry.dart';
import '../providers/settings_providers.dart';
import 'api_key_form_screen.dart';

/// Manage the AI assistant's saved API keys: add, select, edit and delete, and
/// pick the model used with the active key (PRD §6.5, §6.6).
///
/// Keys are kept in secure storage and never leave the device except to the
/// selected provider. Selecting a key switches the active provider.
class ApiKeyScreen extends ConsumerWidget {
  const ApiKeyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final storeAsync = ref.watch(apiKeyStoreProvider);

    return Scaffold(
      appBar: glassAppBar(title: Text(l.aiCoach)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_api_keys',
        onPressed: () => _openForm(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l.addApiKey),
      ),
      body: SafeArea(
        child: AsyncValueView<ApiKeyStore>(
          value: storeAsync,
          data: (store) {
            if (store.entries.isEmpty) {
              return EmptyState(
                icon: Icons.key_rounded,
                title: l.noApiKeysTitle,
                message: l.noApiKeysMessage,
              );
            }
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                if (store.active != null) ...[
                  _ActiveConfigCard(active: store.active!),
                  const SizedBox(height: AppSpacing.lg),
                ],
                Text(l.savedApiKeys,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                for (final entry in store.entries)
                  _ApiKeyTile(
                    entry: entry,
                    active: entry.id == store.activeId,
                    onSelect: () => _select(context, ref, entry),
                    onEdit: () => _openForm(context, ref, entry),
                    onDelete: () => _delete(context, ref, entry),
                  ),
                const SizedBox(height: AppSpacing.lg),
                TextButton.icon(
                  onPressed: () => _clearAll(context, ref),
                  icon: const Icon(Icons.delete_sweep_outlined),
                  label: Text(l.removeAiConfig),
                ),
                const SizedBox(height: 80),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openForm(
    BuildContext context,
    WidgetRef ref, [
    ApiKeyEntry? existing,
  ]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ApiKeyFormScreen(existing: existing),
      ),
    );
    ref.invalidate(apiKeyStoreProvider);
  }

  Future<void> _select(
      BuildContext context, WidgetRef ref, ApiKeyEntry entry) async {
    final l = AppLocalizations.of(context);
    final result = await ref.read(settingsRepositoryProvider).selectApiKey(
          entry.id,
        );
    if (!context.mounted) return;
    ref.invalidate(apiKeyStoreProvider);
    result.fold(
      (failure) =>
          showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error),
      (_) => showGlassSnackBar(
        context,
        l.keySelected(entry.label),
        kind: GlassSnackKind.success,
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, ApiKeyEntry entry) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.deleteApiKeyTitle,
      message: l.deleteApiKeyMessage(entry.label),
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(settingsRepositoryProvider).deleteApiKey(entry.id);
    if (!context.mounted) return;
    ref.invalidate(apiKeyStoreProvider);
    showGlassSnackBar(context, l.apiKeyDeleted, kind: GlassSnackKind.info);
  }

  Future<void> _clearAll(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l.removeAiConfig,
      message: l.removeAllKeysMessage,
      confirmLabel: l.delete,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(settingsRepositoryProvider).clearAiCredentials();
    if (!context.mounted) return;
    ref.invalidate(apiKeyStoreProvider);
    showGlassSnackBar(context, l.aiConfigRemoved, kind: GlassSnackKind.info);
  }
}

/// Shows the active key plus a model picker for its provider.
class _ActiveConfigCard extends ConsumerWidget {
  const _ActiveConfigCard({required this.active});

  final ApiKeyEntry active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);
    final models = AiCatalog.modelsFor(active.provider);
    // The model is stored per key, so read it from the active entry.
    final model = models.contains(active.model) ? active.model : models.first;

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.bolt_rounded, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(l.activeConfiguration, style: theme.textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('${active.label} · ${active.provider.label}',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.md),
          Text(l.model, style: theme.textTheme.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          DropdownButtonFormField<String>(
            initialValue: model,
            items: [
              for (final m in models)
                DropdownMenuItem(value: m, child: Text(m)),
            ],
            onChanged: (m) async {
              if (m == null) return;
              await ref.read(settingsRepositoryProvider).setAiModel(m);
              ref.invalidate(apiKeyStoreProvider);
            },
          ),
        ],
      ),
    );
  }
}

/// A saved key row: tap to activate, with edit/delete actions.
class _ApiKeyTile extends StatelessWidget {
  const _ApiKeyTile({
    required this.entry,
    required this.active,
    required this.onSelect,
    required this.onEdit,
    required this.onDelete,
  });

  final ApiKeyEntry entry;
  final bool active;
  final VoidCallback onSelect;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = AppLocalizations.of(context);

    return Card(
      child: ListTile(
        leading: Icon(
          active
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded,
          color: active ? theme.colorScheme.primary : null,
        ),
        title: Row(
          children: [
            Flexible(child: Text(entry.label, overflow: TextOverflow.ellipsis)),
            if (active) ...[
              const SizedBox(width: AppSpacing.sm),
              _ActiveBadge(label: l.activeKey),
            ],
          ],
        ),
        subtitle: Text('${entry.provider.label} · ${_mask(entry.key)}'),
        onTap: active ? null : onSelect,
        trailing: PopupMenuButton<String>(
          onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
          itemBuilder: (context) => [
            PopupMenuItem(value: 'edit', child: Text(l.edit)),
            PopupMenuItem(value: 'delete', child: Text(l.delete)),
          ],
        ),
      ),
    );
  }

  String _mask(String key) {
    if (key.length <= 4) return '••••';
    return '••••${key.substring(key.length - 4)}';
  }
}

class _ActiveBadge extends StatelessWidget {
  const _ActiveBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
