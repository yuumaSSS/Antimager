import 'package:flutter/material.dart';
import '../../../../shared/widgets/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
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

    return Scaffold(
      appBar: glassAppBar(title: const Text('Settings')),
      body: AsyncValueView<AppSettings>(
        value: settingsAsync,
        data: (settings) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            _SectionLabel('Appearance'),
            Card(
              child: RadioGroup<AppThemeMode>(
                groupValue: settings.themeMode,
                onChanged: (m) => repo.setThemeMode(m!),
                child: Column(
                  children: [
                    for (final mode in AppThemeMode.values)
                      RadioListTile<AppThemeMode>(
                        value: mode,
                        title: Text(_themeLabel(mode)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel('Language'),
            Card(
              child: RadioGroup<AppLanguage>(
                groupValue: settings.language,
                onChanged: (l) => repo.setLanguage(l!),
                child: Column(
                  children: [
                    for (final lang in AppLanguage.values)
                      RadioListTile<AppLanguage>(
                        value: lang,
                        title: Text(_languageLabel(lang)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel('AI Coach'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.key_rounded),
                title: const Text('API Key'),
                subtitle: Text(
                  settings.aiProvider != null
                      ? '${settings.aiProvider!.label} configured'
                      : 'Not configured',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SectionLabel('Help'),
            Card(
              child: ListTile(
                leading: const Icon(Icons.school_rounded),
                title: const Text('Replay tutorial'),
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
                'Antimager · Carpe Diem',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(AppThemeMode m) => switch (m) {
        AppThemeMode.system => 'System default',
        AppThemeMode.light => 'Light',
        AppThemeMode.dark => 'Dark',
      };

  String _languageLabel(AppLanguage l) => switch (l) {
        AppLanguage.english => 'English',
        AppLanguage.indonesian => 'Bahasa Indonesia',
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
