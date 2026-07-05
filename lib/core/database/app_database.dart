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
import 'daos/health_dao.dart';
import 'daos/reward_dao.dart';
import 'daos/settings_dao.dart';
import 'daos/task_dao.dart';
import 'daos/tracker_dao.dart';
import 'daos/user_stats_dao.dart';
import 'tables/achievement_unlock_table.dart';
import 'tables/app_settings_table.dart';
import 'tables/chat_message_table.dart';
import 'tables/health_table.dart';
import 'tables/plan_entry_table.dart';
import 'tables/plan_occurrence_override_table.dart';
import 'tables/plan_series_table.dart';
import 'tables/reminder_table.dart';
import 'tables/reward_table.dart';
import 'tables/subtask_table.dart';
import 'tables/task_table.dart';
import 'tables/tracker_table.dart';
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
    PlanSeries,
    PlanOccurrenceOverrides,
    ChatMessages,
    Trackers,
    TrackerItems,
    HealthProfiles,
    Meals,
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
    TrackerDao,
    HealthDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// Testing constructor that accepts an in-memory or custom executor.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 17;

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
          // (Removed again in v10; this block is kept for upgrade ordering.)
          if (from < 9) {
            await customStatement('''
              CREATE TABLE IF NOT EXISTS plan_templates (
                id TEXT NOT NULL PRIMARY KEY,
                start_minute INTEGER NOT NULL,
                end_minute INTEGER,
                title TEXT NOT NULL,
                note TEXT,
                color_index INTEGER NOT NULL DEFAULT 0,
                recurrence INTEGER NOT NULL,
                interval_days INTEGER NOT NULL DEFAULT 1,
                weekday_mask INTEGER NOT NULL DEFAULT 0,
                start_date INTEGER NOT NULL,
                end_date INTEGER,
                active INTEGER NOT NULL DEFAULT 1,
                created_at INTEGER NOT NULL
              )''');
            await customStatement(
                'ALTER TABLE plan_entries ADD COLUMN template_id TEXT');
            await customStatement(
                'ALTER TABLE plan_entries ADD COLUMN skipped INTEGER NOT NULL '
                'DEFAULT 0');
          }
          // v10: removed the recurring daily-plan ("habit") feature. Drop the
          // templates table and the link/tombstone columns on PlanEntries.
          // Already-materialised occurrences stay as ordinary one-off entries;
          // tombstoned ("this day only" deletions) rows are discarded.
          if (from < 10) {
            await customStatement(
                'DELETE FROM plan_entries WHERE skipped = 1');
            await m.deleteTable('plan_templates');
            // ignore: experimental_member_use
            await m.alterTable(TableMigration(planEntries));
          }
          // v11: recurring daily plans done right — a `PlanSeries` rule plus
          // sparse per-occurrence `PlanOccurrenceOverrides`. Occurrences are
          // computed on read; only deviations are stored.
          if (from < 11) {
            await m.createTable(planSeries);
            await m.createTable(planOccurrenceOverrides);
          }
          // v12: optional location (latitude/longitude/name) on daily-plan
          // entries, recurring series and per-occurrence overrides.
          if (from < 12) {
            await m.addColumn(planEntries, planEntries.latitude);
            await m.addColumn(planEntries, planEntries.longitude);
            await m.addColumn(planEntries, planEntries.locationName);
            await m.addColumn(planSeries, planSeries.latitude);
            await m.addColumn(planSeries, planSeries.longitude);
            await m.addColumn(planSeries, planSeries.locationName);
            await m.addColumn(
                planOccurrenceOverrides, planOccurrenceOverrides.latitude);
            await m.addColumn(
                planOccurrenceOverrides, planOccurrenceOverrides.longitude);
            await m.addColumn(planOccurrenceOverrides,
                planOccurrenceOverrides.locationName);
          }
          // v13: progress trackers plus their entry logs (numeric counter
          // model — replaced in v14).
          if (from < 13) {
            await m.createTable(trackers);
            await customStatement('''
              CREATE TABLE IF NOT EXISTS tracker_entries (
                id TEXT NOT NULL PRIMARY KEY,
                tracker_id TEXT NOT NULL,
                amount REAL NOT NULL,
                note TEXT,
                logged_at INTEGER NOT NULL
              )''');
          }
          // v14: trackers became milestone checklists (counter model dropped).
          // The numeric tracker tables are reset and rebuilt with the new shape
          // — a deliberate clean break (no counter data to carry over).
          if (from < 14) {
            await m.deleteTable('tracker_entries');
            await m.deleteTable('trackers');
            await m.createTable(trackers);
            await m.createTable(trackerItems);
          }
          // v15: optional link (URL) on daily-plan entries, recurring series
          // and per-occurrence overrides (double-tap a plan card opens it).
          if (from < 15) {
            await m.addColumn(planEntries, planEntries.link);
            await m.addColumn(planSeries, planSeries.link);
            await m.addColumn(
                planOccurrenceOverrides, planOccurrenceOverrides.link);
          }
          // v16: the Health tab — the singleton BMI profile and the three
          // AI-recommended meal cards.
          if (from < 16) {
            await m.createTable(healthProfiles);
            await m.createTable(meals);
          }
          // v17: opt-in device location for AI meal recommendations. Two
          // isolates open this file (main + the reminder foreground service)
          // and can race the same upgrade; ADD COLUMN has no IF NOT EXISTS,
          // so skip it when the winner already added the column.
          if (from < 17) {
            final existing = await customSelect(
              "SELECT 1 FROM pragma_table_info('health_profiles') "
              "WHERE name = 'use_location'",
            ).get();
            if (existing.isEmpty) {
              await m.addColumn(healthProfiles, healthProfiles.useLocation);
            }
          }
        },
        beforeOpen: (details) async {
          // Enforce foreign keys (reminders cascade-delete with their task).
          await customStatement('PRAGMA foreign_keys = ON');
          // The app runs TWO connections to this same file: the main isolate
          // and the reminder foreground service's background isolate (it opens
          // its own `AppDatabase()` and writes every 30s). With the default
          // rollback journal and no busy timeout, a user save/delete that
          // coincides with the poller throws SQLITE_BUSY ("database is locked")
          // — which surfaced as failed daily-plan saves/deletes (and duplicate
          // rows when a failed-looking save had actually committed).
          //
          // WAL lets readers and a single writer proceed concurrently, and the
          // busy timeout makes a blocked writer wait-and-retry instead of
          // failing immediately. This runs for every `AppDatabase` instance, so
          // both isolates get the timeout; WAL is persisted on the file once.
          await customStatement('PRAGMA journal_mode = WAL');
          await customStatement('PRAGMA busy_timeout = 8000');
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
