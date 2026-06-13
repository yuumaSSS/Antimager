import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../database/app_database.dart';

/// Provides the single app-wide [AppDatabase] instance.
///
/// Overridden in `main()` / tests so the rest of the app depends only on this
/// provider, never on the concrete construction of the database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Provides the [FlutterSecureStorage] used for sensitive values such as the
/// AI API key (PRD §6.6).
///
/// We deliberately do NOT enable `encryptedSharedPreferences` on Android: that
/// backend generates a Keystore master key and initialises Jetpack
/// `EncryptedSharedPreferences` synchronously on the platform main thread on
/// first access, which freezes the app (ANR) when saving/reading the API key.
/// The default backend is still Keystore-encrypted at rest.
final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// Exposes the current wall-clock time behind a provider so time-dependent
/// logic (deadlines, streaks, penalties) can be deterministically tested.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
