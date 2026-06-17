import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

import 'daos/achievement_dao.dart';
import 'daos/backup_dao.dart';
import 'daos/chat_dao.dart';
import 'daos/daily_plan_dao.dart';
import 'daos/reward_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/task_dao.dart';
import 'daos/user_stats_dao.dart';
import 'tables/achievement_unlock_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/chat_message_table.dart';
import 'tables/plan_entry_table.dart';
import 'tables/plan_template_table.dart';
import 'tables/reminder_table.dart';
import 'tables/reward_table.dart';
import 'tables/subtask_table.dart';
import 'tables/task_table.dart';
import 'tables/user_stats_table.dart';

part 'app_database.g.dart';

/// The single Drift SQLite database for the whole app.
///
/// All persistence (tasks, rewards, history, points, streak, settings) lives
/// on-device here — there is no cloud sync (PRD §6.10). Feature repositories
/// talk to the database exclusively through the DAOs registered below.
@DriftDatabase(
  tables: [
    Tasks,
    Reminders,
    Subtasks,
    Rewards,
    RewardRedemptions,
    UserStats,
    AppSettingsTable,
    AchievementUnlocks,
    PlanEntries,
    PlanTemplates,
    ChatMessages,
  ],
  daos: [
    TaskDao,
    RewardDao,
    UserStatsDao,
    SettingsDao,
    BackupDao,
    AchievementDao,
    DailyPlanDao,
    ChatDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Testing constructor that accepts an in-memory or custom executor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
        },
        onUpgrade: (m, from, to) async {
          // v2: per-provider AI model selection (PRD §6.5).
          if (from < 2) {
            await m.addColumn(appSettingsTable, appSettingsTable.aiModel);
          }
          // v3: dropped the unused aiBackendUrl column (AI now calls providers
          // directly on-device, no backend). Recreate the table from the
          // current schema; columns still present are preserved by name.
          if (from < 3) {
            // ignore: experimental_member_use
            await m.alterTable(TableMigration(appSettingsTable));
          }
          // v4: recurring tasks (Tasks.recurrence), subtask checklists, and
          // achievement/badge unlocks.
          if (from < 4) {
            await m.addColumn(tasks, tasks.recurrence);
            await m.createTable(subtasks);
            await m.createTable(achievementUnlocks);
          }
          // v5: streak freezes.
          if (from < 5) {
            await m.addColumn(userStats, userStats.streakFreezes);
          }
          // v6: daily-plan entries.
          if (from < 6) {
            await m.createTable(planEntries);
          }
          // v7: a 10-minutes-before reminder for plan entries.
          if (from < 7) {
            await m.addColumn(planEntries, planEntries.reminderFired);
          }
          // v8: persisted chatbot conversation.
          if (from < 8) {
            await m.createTable(chatMessages);
          }
          // v9: recurring daily-plan templates (habits) plus the link/tombstone
          // columns on PlanEntries for the rows they materialise into.
          if (from < 9) {
            await m.createTable(planTemplates);
            await m.addColumn(planEntries, planEntries.templateId);
            await m.addColumn(planEntries, planEntries.skipped);
          }
        },
        beforeOpen: (details) async {
          // Enforce foreign keys (reminders cascade-delete with their task).
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}

/// Opens the on-device SQLite file lazily on a background isolate.
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'antimager.sqlite'));

    // Work around old Android sqlite versions and temp-dir issues.
    if (Platform.isAndroid) {
      await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
    }
    final cacheBase = (await getTemporaryDirectory()).path;
    sqlite3.tempDirectory = cacheBase;

    return NativeDatabase.createInBackground(file);
  });
}
