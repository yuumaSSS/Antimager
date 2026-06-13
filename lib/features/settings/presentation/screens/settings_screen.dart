import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';
import '../../domain/entities/app_settings.dart';
import '../providers/settings_providers.dart';
import 'api_key_screen.dart';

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
      body: AsyncValueView<AppSettings>(
        value: settingsAsync,
        data: (settings) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _SectionLabel(loc.appearance),
            Card(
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
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel(loc.language),
            Card(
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
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel(loc.aiCoach),
            Card(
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
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel(loc.help),
            Card(
              child: ListTile(
                leading: const Icon(Icons.school_rounded),
                title: Text(loc.replayTutorial),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () async {
                  await repo.setOnboardingCompleted(false);
                  if (!context.mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const OnboardingScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: Text(
                loc.aboutTagline,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(AppLocalizations loc, AppThemeMode m) => switch (m) {
        AppThemeMode.system => loc.themeSystem,
        AppThemeMode.light => loc.themeLight,
        AppThemeMode.dark => loc.themeDark,
      };

  String _languageLabel(AppLocalizations loc, AppLanguage lang) => switch (lang) {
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
