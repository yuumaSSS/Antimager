import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'core/bootstrap/app_bootstrap.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialise platform services (timezone, notifications) and collect the
  // Riverpod overrides the app runs with.
  final overrides = await AppBootstrap.createOverrides();
  final container = ProviderContainer(overrides: overrides);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const AntimagerApp(),
    ),
  );

  // Startup side effects (overdue-task penalty sweep, streak maintenance,
  // reminder re-arm, recurring-plan materialisation). Run after the first frame
  // — never awaited before runApp — so a slow step (notably OEM notification
  // scheduling when many recurring-plan reminders are re-armed) can never wedge
  // the app behind the splash screen. The UI updates reactively as they finish.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    AppBootstrap.onAppStart(container);
  });
}
