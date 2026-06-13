import 'package:drift/drift.dart';

/// Singleton table (id = 1) for non-secret user preferences (PRD §7 Settings).
///
/// The AI API key itself is NOT stored here — it lives in
/// `flutter_secure_storage` (PRD §6.6). Only the chosen provider and
/// non-sensitive flags are persisted in the database.
@DataClassName('AppSettingsRow')
class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  IntColumn get id => integer().withDefault(const Constant(1))();

  /// Language code: 'en' or 'id' (PRD §2).
  TextColumn get languageCode =>
      text().withDefault(const Constant('en'))();

  /// Theme mode, stored as the enum index (0 system, 1 light, 2 dark).
  IntColumn get themeMode => integer().withDefault(const Constant(0))();

  /// Whether onboarding has been completed (PRD §6.7).
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();

  /// Selected AI provider index (see `AiProvider` enum), null if unset.
  IntColumn get aiProvider => integer().nullable()();

  /// Selected model id for the chosen provider (e.g. 'gemini-2.5-flash').
  TextColumn get aiModel => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
