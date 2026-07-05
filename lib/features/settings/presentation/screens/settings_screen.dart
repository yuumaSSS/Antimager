import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/tab_visits.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/result.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/pop_in.dart';
import '../../../backup/presentation/providers/backup_providers.dart';
import '../../../onboarding/presentation/tour.dart';
import '../../../tasks/presentation/providers/task_providers.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';
import 'api_key_screen.dart';

/// How a backup export is delivered: saved to a local folder or shared out.
enum _ExportMethod { device, share }

/// Settings: theme, language, AI key, and replay tutorial (PRD §7).
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final repo = ref.read(settingsRepositoryProvider);
    final loc = AppLocalizations.of(context);

    return Scaffold(
      appBar: glassAppBar(title: Text(loc.navSettings)),
      body: SafeArea(
        child: AsyncValueView<AppSettings>(
          value: settingsAsync,
          data: (settings) {
            // Folding the visit count into the PopIn keys remounts them, so
            // the entrance replays every time this tab is opened.
            final visit = ref.watch(tabVisitProvider(AppTabs.settings));
            Widget section(int i, String label, Widget card) => PopIn(
                  key: ValueKey('settings-$i-$visit'),
                  delay: Duration(milliseconds: 40 * i),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_SectionLabel(label), card],
                  ),
                );

            return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              section(0, loc.appearance, Card(
                child: RadioGroup<AppThemeMode>(
                  groupValue: settings.themeMode,
                  onChanged: (m) => repo.setThemeMode(m!),
                  child: Column(
                    children: [
                      for (final mode in AppThemeMode.values)
                        RadioListTile<AppThemeMode>(
                          value: mode,
                          title: Text(_themeLabel(loc, mode)),
                        ),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: AppSpacing.lg),
              section(1, loc.language, Card(
                child: RadioGroup<AppLanguage>(
                  groupValue: settings.language,
                  onChanged: (lang) => repo.setLanguage(lang!),
                  child: Column(
                    children: [
                      for (final lang in AppLanguage.values)
                        RadioListTile<AppLanguage>(
                          value: lang,
                          title: Text(_languageLabel(loc, lang)),
                        ),
                    ],
                  ),
                ),
              )),
              const SizedBox(height: AppSpacing.lg),
              section(2, loc.aiCoach, Card(
                child: ListTile(
                  leading: const Icon(Icons.key_rounded),
                  title: Text(loc.apiKey),
                  subtitle: Text(
                    settings.aiProvider != null
                        ? loc.aiConfigured(settings.aiProvider!.label)
                        : loc.notConfigured,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
                  ),
                ),
              )),
              const SizedBox(height: AppSpacing.lg),
              section(3, loc.dataSection, Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.upload_file_rounded),
                      title: Text(loc.exportData),
                      subtitle: Text(loc.exportDataDesc),
                      onTap: () => _exportData(context, ref),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.download_rounded),
                      title: Text(loc.importData),
                      subtitle: Text(loc.importDataDesc),
                      onTap: () => _importData(context, ref),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: AppSpacing.lg),
              section(4, loc.help, Card(
                child: ListTile(
                  leading: const Icon(Icons.school_rounded),
                  title: Text(loc.replayTutorial),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    // Switch to the Tasks tab (where the tour targets live) and
                    // ask AppShell to start the guided tour.
                    ref.read(replayTourProvider.notifier).state++;
                  },
                ),
              )),
              const SizedBox(height: AppSpacing.xl),
              Center(
                child: Text(
                  loc.aboutTagline,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            );
          },
        ),
      ),
    );
  }

  /// Exports all data to a JSON file. Asks the user whether to save it to a
  /// folder on this device or hand it to the OS share sheet (Drive, email, …).
  Future<void> _exportData(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final method = await _chooseExportMethod(context);
    if (method == null || !context.mounted) return;

    final result = await ref.read(backupServiceProvider).export();
    if (!context.mounted) return;
    switch (result) {
      case FailureResult(:final failure):
        showGlassSnackBar(context, failure.message, kind: GlassSnackKind.error);
      case Success(:final value):
        final stamp = DateTime.now().toIso8601String().split('T').first;
        final fileName = 'antimager-backup-$stamp.json';
        if (method == _ExportMethod.device) {
          await _saveToDevice(context, value, fileName);
        } else {
          await _shareBackup(context, value, fileName, loc.exportData);
        }
    }
  }

  /// Writes [content] to a user-chosen folder via the system "Save as" dialog.
  Future<void> _saveToDevice(
    BuildContext context,
    String content,
    String fileName,
  ) async {
    final loc = AppLocalizations.of(context);
    final savedPath = await FilePicker.platform.saveFile(
      dialogTitle: loc.saveToDevice,
      fileName: fileName,
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: utf8.encode(content),
    );
    if (savedPath == null || !context.mounted) return;
    showGlassSnackBar(
      context,
      loc.exportSavedTo(savedPath),
      kind: GlassSnackKind.success,
    );
  }

  /// Writes [content] to a temp file and opens the OS share sheet.
  Future<void> _shareBackup(
    BuildContext context,
    String content,
    String fileName,
    String subject,
  ) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(content);
    await Share.shareXFiles([
      XFile(file.path, mimeType: 'application/json'),
    ], subject: subject);
  }

  /// Bottom-sheet chooser: save locally vs. share.
  Future<_ExportMethod?> _chooseExportMethod(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return showModalBottomSheet<_ExportMethod>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: GlassContainer(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md,
                    AppSpacing.sm,
                    AppSpacing.md,
                    0,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      loc.exportChooseMethod,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.folder_rounded),
                  title: Text(loc.saveToDevice),
                  subtitle: Text(loc.saveToDeviceDesc),
                  onTap: () =>
                      Navigator.of(context).pop(_ExportMethod.device),
                ),
                ListTile(
                  leading: const Icon(Icons.share_rounded),
                  title: Text(loc.shareBackup),
                  subtitle: Text(loc.shareBackupDesc),
                  onTap: () => Navigator.of(context).pop(_ExportMethod.share),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Lets the user pick a backup file and restores it, replacing all data.
  Future<void> _importData(BuildContext context, WidgetRef ref) async {
    final loc = AppLocalizations.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: loc.importData,
      message: loc.importWarning,
      confirmLabel: loc.importData,
      destructive: true,
    );
    if (confirmed != true || !context.mounted) return;

    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );
    final path = picked?.files.singleOrNull?.path;
    if (path == null) return;

    final content = await File(path).readAsString();
    final result = await ref.read(backupServiceProvider).import(content);
    if (!context.mounted) return;
    result.fold(
      (failure) => showGlassSnackBar(
        context,
        failure.message,
        kind: GlassSnackKind.error,
      ),
      (_) {
        // Reactive Drift streams refresh the UI; reschedule the restored
        // tasks' future reminders (timers don't survive the data swap).
        ref.read(rearmRemindersProvider)();
        showGlassSnackBar(
          context,
          loc.importSuccess,
          kind: GlassSnackKind.success,
        );
      },
    );
  }

  String _themeLabel(AppLocalizations loc, AppThemeMode m) => switch (m) {
    AppThemeMode.system => loc.themeSystem,
    AppThemeMode.light => loc.themeLight,
    AppThemeMode.dark => loc.themeDark,
  };

  String _languageLabel(AppLocalizations loc, AppLanguage lang) =>
      switch (lang) {
        AppLanguage.english => loc.langEnglish,
        AppLanguage.indonesian => loc.langIndonesian,
        AppLanguage.mandarin => loc.langMandarin,
        AppLanguage.japanese => loc.langJapanese,
        AppLanguage.arabic => loc.langArabic,
      };
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
