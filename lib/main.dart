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

  // Startup side effects (overdue-task penalty sweep).
  await AppBootstrap.onAppStart(container);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const AntimagerApp(),
    ),
  );
}
