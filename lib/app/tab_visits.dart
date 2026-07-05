import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Shell tab indices that screens need to reference (see `AppShell._tabs`).
class AppTabs {
  AppTabs._();

  static const int tasks = 0;
  static const int plan = 1;
}

/// Bumped by the shell every time a tab becomes the active one. Screens fold
/// the count into their `PopIn` keys so the sticker entrance replays on every
/// visit, not just on the first build (the `IndexedStack` keeps tabs alive, so
/// without this the one-shot animation would only ever run once).
final tabVisitProvider = StateProvider.family<int, int>((ref, tabIndex) => 0);
