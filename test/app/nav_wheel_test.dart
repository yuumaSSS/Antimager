import 'package:antimager/app/widgets/nav_wheel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const destinations = [
    NavWheelDestination(
        icon: Icons.grid_view_outlined,
        selectedIcon: Icons.grid_view_rounded,
        label: 'Tasks'),
    NavWheelDestination(
        icon: Icons.event_note_outlined,
        selectedIcon: Icons.event_note_rounded,
        label: 'Plan'),
    NavWheelDestination(
        icon: Icons.card_giftcard_outlined,
        selectedIcon: Icons.card_giftcard_rounded,
        label: 'Rewards'),
    NavWheelDestination(
        icon: Icons.settings_outlined,
        selectedIcon: Icons.settings_rounded,
        label: 'Settings'),
  ];

  Widget host(
    FixedExtentScrollController controller,
    int index,
    ValueChanged<int> onSelected,
  ) {
    return MaterialApp(
      home: Scaffold(
        bottomNavigationBar: NavWheel(
          controller: controller,
          selectedIndex: index,
          destinations: destinations,
          onSelected: onSelected,
        ),
      ),
    );
  }

  testWidgets('lays out (rotation recipe) and renders destination labels',
      (tester) async {
    final c = FixedExtentScrollController(initialItem: 0);
    addTearDown(c.dispose);
    await tester.pumpWidget(host(c, 0, (_) {}));
    await tester.pump();

    // A broken RotatedBox/ListWheelScrollView layout would throw on pump.
    expect(tester.takeException(), isNull);
    expect(find.byType(ListWheelScrollView), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Plan'), findsOneWidget);
  });

  testWidgets('tapping the centred item reports its index', (tester) async {
    final c = FixedExtentScrollController(initialItem: 0);
    addTearDown(c.dispose);
    int? selected;
    await tester.pumpWidget(host(c, 0, (i) => selected = i));
    await tester.pump();

    await tester.tap(find.text('Tasks'));
    expect(selected, 0);
  });

  testWidgets('scrolling the wheel to another item reports its index',
      (tester) async {
    final c = FixedExtentScrollController(initialItem: 0);
    addTearDown(c.dispose);
    int? selected;
    await tester.pumpWidget(host(c, 0, (i) => selected = i));
    await tester.pump();

    c.jumpToItem(2);
    await tester.pump();
    expect(selected, 2);
  });

  // Regression: a plain Center in the bottomNavigationBar slot expands to fill
  // the loose height the Scaffold gives it, swallowing the body and floating the
  // bar in the middle of a blank screen. NavWheelDock must keep the bar short
  // and bottom-docked so the body keeps (almost) the whole screen.
  testWidgets('NavWheelDock stays short and bottom-docked, body kept',
      (tester) async {
    final c = FixedExtentScrollController(initialItem: 0);
    addTearDown(c.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: const Center(child: Text('BODY')),
          bottomNavigationBar: NavWheelDock(
            child: SizedBox(
              height: NavWheel.height,
              child: NavWheel(
                controller: c,
                selectedIndex: 0,
                destinations: destinations,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final screen = tester.getSize(find.byType(Scaffold));
    final wheel = tester.getRect(find.byType(NavWheel));

    // The bar is only about the pill height — nowhere near full screen.
    expect(wheel.height, lessThan(120));
    // It sits at the bottom, not floating in the middle.
    expect(wheel.bottom, greaterThan(screen.height - 120));
    // The body still rendered (wasn't collapsed to zero height).
    expect(find.text('BODY'), findsOneWidget);
  });
}
