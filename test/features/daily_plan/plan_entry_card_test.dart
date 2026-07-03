import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:antimager/features/daily_plan/domain/entities/plan_entry.dart';
import 'package:antimager/features/daily_plan/domain/entities/plan_location.dart';
import 'package:antimager/features/daily_plan/presentation/widgets/plan_entry_card.dart';
import 'package:antimager/l10n/app_localizations.dart';

PlanEntry _entry({PlanLocation? location, String? link}) => PlanEntry(
      id: 'e1',
      date: DateTime(2026, 7, 3),
      startMinute: 9 * 60,
      title: 'Standup',
      location: location,
      link: link,
      createdAt: DateTime(2026, 7, 1),
    );

Widget _host(
  PlanEntry entry, {
  VoidCallback? onLongPress,
  VoidCallback? onDoubleTap,
}) =>
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: PlanEntryCard(
          entry: entry,
          isFirst: true,
          isLast: true,
          onTap: () {},
          onToggleDone: () {},
          onDoubleTap: onDoubleTap,
          onLongPress: onLongPress,
        ),
      ),
    );

void main() {
  testWidgets('long-pressing a located entry fires the callback',
      (tester) async {
    var longPressed = 0;
    final entry = _entry(
      location: const PlanLocation(latitude: -6.17539, longitude: 106.82715),
    );
    await tester.pumpWidget(_host(entry, onLongPress: () => longPressed++));

    await tester.longPress(find.text('Standup'));
    await tester.pumpAndSettle();

    expect(longPressed, 1);
  });

  testWidgets('double-tapping a linked entry fires the callback',
      (tester) async {
    var doubleTapped = 0;
    final entry = _entry(link: 'https://meet.google.com/xyz');
    await tester.pumpWidget(_host(entry, onDoubleTap: () => doubleTapped++));

    await tester.tap(find.text('Standup'));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tap(find.text('Standup'));
    await tester.pumpAndSettle();

    expect(doubleTapped, 1);
    expect(find.text('https://meet.google.com/xyz'), findsOneWidget);
  });

  testWidgets('an entry without a location long-presses inert', (tester) async {
    await tester.pumpWidget(_host(_entry(), onLongPress: null));

    await tester.longPress(find.text('Standup'));
    await tester.pumpAndSettle();
    // No callback wired (mirrors DailyPlanScreen gating on entry.location) —
    // just must not throw or toggle anything.
    expect(find.text('Standup'), findsOneWidget);
  });
}
