import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/ambient_background.dart';
import '../shared/widgets/celebration.dart';
import 'app_shell.dart';

/// Root application widget. Picks the theme from settings and decides between
/// the onboarding flow and the main shell (PRD §6.7).
class AntimagerApp extends ConsumerWidget {
  const AntimagerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'Antimager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      // Paint the liquid-glass backdrop behind every route. Routes use
      // transparent scaffolds, so this shows through and the glass surfaces
      // (app bars, nav bar, hero cards) frost it.
      builder: (context, child) => AmbientBackground(
        child: CelebrationOverlay(child: child ?? const SizedBox.shrink()),
      ),
      home: const _RootGate(),
    );
  }
}

/// Shows onboarding until it has been completed, then the app shell.
class _RootGate extends ConsumerWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    return settings.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, _) => const AppShell(),
      // The first-run tutorial is now an in-app guided tour started by AppShell
      // itself, so the shell is shown regardless of onboarding state.
      data: (_) => const AppShell(),
    );
  }
}
