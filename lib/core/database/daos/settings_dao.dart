import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/app_settings_table.dart';

part 'settings_dao.g.dart';

/// Data-access object for the singleton app-settings row.
@DriftAccessor(tables: [AppSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  static const int _rowId = 1;

  /// Returns the singleton settings row, creating defaults on first access.
  Future<AppSettingsRow> getSettings() async {
    final existing = await (select(appSettingsTable)
          ..where((s) => s.id.equals(_rowId)))
        .getSingleOrNull();
    if (existing != null) return existing;

    await into(appSettingsTable).insert(
      const AppSettingsTableCompanion(id: Value(_rowId)),
      mode: InsertMode.insertOrIgnore,
    );
    return (select(appSettingsTable)..where((s) => s.id.equals(_rowId)))
        .getSingle();
  }

  /// Watches the settings row, emitting defaults if it has not been created
  /// yet (avoids a `watchSingle` error before first write).
  Stream<AppSettingsRow> watchSettings() {
    return (select(appSettingsTable)..where((s) => s.id.equals(_rowId)))
        .watch()
        .map((rows) => rows.isEmpty ? _defaults : rows.first);
  }

  static final _defaults = AppSettingsRow(
    id: _rowId,
    languageCode: 'en',
    themeMode: 0,
    onboardingCompleted: false,
  );

  Future<void> updateSettings(AppSettingsTableCompanion changes) async {
    await getSettings(); // ensure the row exists
    await (update(appSettingsTable)..where((s) => s.id.equals(_rowId)))
        .write(changes);
  }
}
