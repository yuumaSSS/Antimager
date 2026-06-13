import 'package:anti_mager/core/theme/app_theme.dart';
import 'package:anti_mager/l10n/app_localizations.dart';
import 'package:anti_mager/features/gamification/domain/entities/user_stats.dart';
import 'package:anti_mager/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:anti_mager/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:anti_mager/features/tasks/domain/entities/task.dart';
import 'package:anti_mager/features/tasks/presentation/providers/task_providers.dart';
import 'package:anti_mager/features/tasks/presentation/screens/task_board_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget rendering tests for key screens.
///
/// These exercise the real UI but override the high-level stream providers
/// with synthetic streams, so rendering doesn't depend on the native SQLite
/// database (whose async I/O doesn't advance under `flutter_test`'s fake
/// async). Business-logic over the real database is covered by the
/// integration tests under `test/features/`.
void main() {
  Widget host(Widget child, {List<Override> overrides = const []}) {
    return ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.light(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: child,
      ),
    );
  }

  testWidgets('OnboardingScreen renders the first tutorial page',
      (tester) async {
    await tester.pumpWidget(host(const OnboardingScreen()));
    await tester.pump();

    expect(find.text('Skip'), findsOneWidget);
    expect(
      find.text('Prioritise with the Eisenhower Matrix'),
      findsOneWidget,
    );
    expect(find.text('Next'), findsOneWidget);
  });

  testWidgets('TaskBoardScreen renders the four quadrants and summary',
      (tester) async {
    await tester.pumpWidget(
      host(
        const TaskBoardScreen(),
        overrides: [
          allTasksProvider.overrideWith((ref) => Stream.value(const <Task>[])),
          userStatsProvider
              .overrideWith((ref) => Stream.value(const UserStats())),
        ],
      ),
    );
    await tester.pump();

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Do First'), findsOneWidget);
    expect(find.text('Schedule'), findsOneWidget);
    expect(find.text('Delegate'), findsOneWidget);
    expect(find.text('Eliminate'), findsOneWidget);
    // New Task FAB is present.
    expect(find.text('New Task'), findsOneWidget);
  });
}
