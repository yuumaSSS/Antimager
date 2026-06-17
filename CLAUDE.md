# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

**Antimager** is a Flutter mobile app that helps users prioritize tasks using the Eisenhower Matrix (4 quadrants) with a gamification system (points, rewards, streaks). Target platforms: Android (min API 26) and iOS (min iOS 14). Full product spec is in `prd.txt`.

## Commands

```bash
# Install dependencies
flutter pub get

# Run (development)
flutter run -d android     # connected device/emulator (primary target)
flutter run -d chrome      # browser (UI only; native SQLite won't work on web)

# Run headless (CI / agent)
flutter run -d web-server --web-port 8080   # then screenshot via Chromium headless

# Tests
flutter test
flutter test test/features/gamification/streak_calculator_test.dart   # single test file

# Lint & static analysis
flutter analyze

# Code generation (Drift). Re-run after editing any table/DAO under lib/core/database/.
dart run build_runner build       # one-shot
dart run build_runner watch       # continuous

# Regenerate native splash (after changing logo or colors in pubspec.yaml)
dart run flutter_native_splash:create
```

Flutter is installed at `/home/y3/flutter`.

## Architecture

Stack: **Drift (SQLite) + Riverpod + feature-first Clean Architecture**. Local-first — all data lives on-device, there is no server or cloud sync (PRD §6.10). Targets Android/iOS; not configured for web (the native-SQLite opener uses `dart:ffi`).

### Layering (per feature under `lib/features/<feature>/`)
- **`domain/`** — pure Dart, no Flutter/Drift imports: `entities/` (immutable value objects), `repositories/` (abstract contracts), `services/` (pure logic e.g. `StreakCalculator`), `usecases/` (orchestration across repositories).
- **`data/`** — `repositories/` (Drift-backed implementations of the domain contracts) and `mappers/` (Drift row ↔ entity). Maps thrown exceptions to `Failure`s.
- **`presentation/`** — `providers/` (Riverpod wiring), `screens/` (full pages), `widgets/` (feature-scoped components). Screens are `ConsumerWidget`/`ConsumerStatefulWidget`; they call use cases/repos via `ref.read(...)` for mutations and watch `StreamProvider`s for reactive data.

### App / UI structure
- **`lib/app/`** — `AntimagerApp` (root `MaterialApp`, theme from settings) and `AppShell` (6-tab `NavigationBar`: Tasks, Plan, Rewards, Coach, Stats, Settings). Tab indices are referenced by the tour (`TourKeys.steps`), so inserting a tab means updating those indices. `main.dart` builds a `ProviderContainer` with bootstrap overrides, runs the overdue sweep, then `runApp`. The first-run tutorial is an **in-app guided tour** (`showcaseview`) hosted by `AppShell`: it wraps the shell in a `ShowCaseWidget` and, when `onboardingCompleted` is false, auto-highlights real UI across tabs (summary, quadrants, add button, agenda/search, nav bar, Daily Plan, Rewards, AI coach, Statistics) instead of a separate screen. Tour keys + the `replayTourProvider` (Settings → Replay tutorial bumps it) live in `lib/features/onboarding/presentation/tour.dart`; finishing the tour sets `onboardingCompleted = true`. There is no `OnboardingScreen`.
- **`lib/core/theme/`** — `AppColors` (clean-pastel palette + per-quadrant accents via `AppColors.forQuadrant`), `AppSpacing` (spacing/radius/`depth` scale), `AppTheme` (Material 3 light/dark).
- **`lib/shared/widgets/`** — cross-feature presentational widgets: `DepthCard`/`DepthButton` (Duolingo-style layered "bottom border" + press-down), `EmptyState`, `PointsBadge`, `AsyncValueView<T>` (loading/error/data boilerplate), `showConfirmDialog`.
- **Liquid-glass system**: `AmbientBackground` (gradient + blurred color blobs) is installed app-wide via `MaterialApp.builder` and shows through because scaffolds/app bars are transparent (`AppTheme`). Frosted surfaces use `GlassContainer` / `glassAppBar()` (`shared/widgets/glass.dart`) and the `_GlassNavBar` in `AppShell` — all `BackdropFilter` blur. Keep blur to a few chrome/hero surfaces; list cards (`DepthCard`) are blur-free translucent for performance. **Gotcha**: a `BoxDecoration` with `borderRadius` must use a *uniform* `Border` (or bottom-only) — non-uniform borders + radius throw at paint; use a gradient for edge sheen instead.
- Quadrant UI metadata (label/subtitle/icon) is a presentation-layer extension `QuadrantUi` in `lib/features/tasks/presentation/quadrant_ui.dart` — keeps the domain `Quadrant` enum UI-free.
- Navigation is plain `Navigator.push(MaterialPageRoute(...))` (no router package); tabs use `IndexedStack` to preserve state.
- Charts use `fl_chart` (statistics bar chart + quadrant donut).

### Localization (i18n)
- Full `flutter_localizations` + gen-l10n setup. ARB files in `lib/l10n/app_*.arb` (en, id, zh, ja, ar); `l10n.yaml` config; generated `AppLocalizations` in `lib/l10n/app_localizations.dart` (run `flutter gen-l10n` after editing ARBs, also runs on build). `en` is the template.
- Access strings via `AppLocalizations.of(context)` (non-null — `nullable-getter: false`). Convention: `final l = AppLocalizations.of(context);` then `l.someKey` / `l.withPlaceholder(x)`.
- Quadrant labels are localized through `QuadrantUi.label(l)` / `.subtitle(l)` (the `icon` getter stays plain) — pass the `AppLocalizations`.
- Locale is driven by `settingsProvider.language` → `localeProvider` → `MaterialApp.locale`; `AppLanguage` (en/id/zh/ja/ar) persists its `code`. Arabic renders RTL automatically (MaterialApp Directionality).
- Adding a string: add the key to **every** ARB (placeholders need `@key` metadata in `app_en.arb`), then use `l.key`. Any widget tree under test needs `AppLocalizations.localizationsDelegates` (see `test/app/app_smoke_test.dart`).

> Not yet built (flagged follow-ups): celebration **sound**, and the dedicated **flame streak** animation (PRD §8). (Done: confetti + checkmark pop + "+N" points fly-up on task completion via the app-wide `CelebrationOverlay`; custom-reminder editing UI on the task form via `_RemindersEditor`; API-key "Test connection" validation — the form's _test() makes one minimal `sendMessage` to the chosen provider via `aiChatServiceFor`, independent of Save so offline saves still work.)

### Task & gamification follow-ups (added)
These extend the base PRD and live alongside the core flows:
- **Recurring tasks** — `Recurrence` enum (`none`/`daily`/`weekly`/`monthly`) on `Task`/`TaskDraft` (persisted as `Tasks.recurrence`). Set on the task form (`_RecurrenceSelector`). On completion, `CompleteTask` spawns the next occurrence via the injected `CreateTask`, shifting the deadline (and custom reminders) forward by one period (`Recurrence.next`). `monthly` clamps overflowing days.
- **Subtasks / checklist** — `Subtasks` table + `Subtask` entity; CRUD on `TaskRepository` (`watchSubtasks`/`addSubtask`/`setSubtaskDone`/`deleteSubtask`) via `TaskDao`. Live checklist on the detail screen (`SubtaskChecklist`); initial items collectable on the create form (`TaskDraft.subtaskTitles`, persisted in `createTask`). Cascade-delete with the task.
- **Search / filter / sort** — `TaskSearchScreen` (search icon in the board app bar): in-memory text search over title/description on `allTasksProvider`, status filter, and sort by deadline/points/newest (`TaskSort`).
- **Drag & drop quadrant move** — `QuadrantTasksScreen` is now stateful; tiles are `LongPressDraggable<Task>` and a `_MoveTargets` bar of the other 3 quadrants (DragTargets) slides up during a drag; dropping calls `TaskRepository.moveToQuadrant`.
- **Level / Rank** — pure `LevelService` (`gamification/domain/services`) derives level + progress from total points (threshold `25*(L-1)*L`, capped at level 100). `levelProvider`; `LevelBadge` (dashboard summary) and `LevelProgressCard` (statistics).
- **Achievements / badges** — `features/achievements/`: fixed `AchievementCatalog` (task-count / total-points / longest-streak thresholds), persisted to `AchievementUnlocks`. `EvaluateAchievements` use case runs after each completion (`evaluateAchievements()` helper in `achievement_notifier.dart`, called from both UI completion sites; the chatbot's `complete_task` runs the same use case directly, without the celebration UI) — unlocks newly earned badges, fires a celebration + glass snackbar. Grid in `AchievementsScreen` (linked from Statistics); strings keyed by stable id in the ARBs (`achievement_ui.dart`).
- **Notification "Mark done" / "Snooze 1h" actions** — reminder notifications carry two `AndroidNotificationAction`s (`completeTaskActionId`, `snoozeTaskActionId`). Tapping routes through `notification_action_handler.dart` (`onNotificationResponse` foreground + top-level `notificationTapBackground` entry point) which opens its **own** `AppDatabase`: "Mark done" runs `CompleteTask` (no-op scheduler); "Snooze" inserts a fresh reminder row at `now + AppConstants.reminderSnooze` (the reliable DB path the foreground service/re-arm pick up) and best-effort `zonedSchedule`s it. Works even when the app is killed — mirroring the foreground service's own-DB pattern. Handlers are registered in both `AppBootstrap.initialize` and the foreground service's plugin init; the manifest's existing `ActionBroadcastReceiver` routes the tap.
- **Agenda view** — `TaskAgendaScreen` (calendar icon in the board app bar): active tasks grouped into deadline buckets (Overdue / Today / Tomorrow / This week / Later / No deadline) over `allTasksProvider`.
- **Celebration sound + flame** — `CelebrationController.celebrate()` now also fires `HapticFeedback.mediumImpact()` + `SystemSound.play(alert)` (dependency-free, no audio asset). `StreakFlame` (`gamification/presentation/widgets`) is an animated, flickering flame whose size/glow/speed scale with the streak length (saturating at 30 days); it replaces the static fire icon in the board summary and honours reduce-motion.
- **Daily plan** (`features/daily_plan/`) — a time-blocked schedule per day. Table `PlanEntries` (schema v6): date-only `date`, `startMinute`/`endMinute` as minutes-from-midnight (domain stays `TimeOfDay`-free), title, note, done, `colorIndex`, createdAt. `DailyPlanRepository`/`Impl` over `DailyPlanDao` (add/update/setDone/delete/`entriesForDate`); `DailyPlanScreen` is the **2nd nav tab** — a week date-strip (`PlanDateStrip`), a glass header with a progress ring, and a vertical timeline of colour-coded `PlanEntryCard`s; entries are added/edited via the glass `showPlanEntryFormSheet` (uses the glass time pickers + a pastel `PlanPalette` chooser). Selected day in `selectedPlanDateProvider`, entries via `planEntriesProvider(date)`. **Mutations go through use cases** (`SavePlanEntry`/`DeletePlanEntry`/`SetPlanEntryDone`) — not the repo directly — because each entry has a **reminder 10 minutes before its start** (`AppConstants.planReminderLead`). `PlanReminderService` owns it: a stable notification id from the entry id, scheduled via the generic `NotificationScheduler.scheduleAt` (in-app timer + AlarmManager backstop), re-armed on launch by `RearmPlanReminders` (in `onAppStart`), and delivered when the app is killed by the `ReminderForegroundService` poller (which also scans `PlanEntries`, guarded by `reminderFired` so it fires once — `v7`). The chatbot can build the plan too: `PlanChatTools` (`create_plan_entry`/`update_plan_entry`/`delete_plan_entry`/`complete_plan_entry`, times as `HH:mm`, date defaults to today) runs through the same use cases (so AI-built entries get reminders and completing one cancels its reminder), wired into `SendChatMessage` (routed by `toolNames`); today's plan is in the chat context. Included in backup.
- **Recurring daily plans / habits** — a plan entry can repeat **daily**, **weekly on chosen weekday(s)**, or **every N days**, with an optional **end date** (set on the same form via `_RepeatSelector`). A repeating plan is stored once as a `PlanTemplates` row (`PlanRecurrence` enum daily/weekly/everyNDays + `intervalDays`/`weekdayMask` + `startDate`/`endDate`; schema v9); pure schedule logic lives in `PlanRecurrenceService` (`matches`/`occurrences`, unit-tested). It is **materialised lazily** into ordinary `PlanEntries` rows (carrying `templateId`) so reminders, the done toggle, progress ring and backup all work unchanged — `materializeForRange` only inserts a row when none exists for a `(template, day)`, so it never duplicates or clobbers an edited/done/skipped occurrence. Materialisation runs from `MaterializePlanEntries` on three paths: when the viewed day changes (`planMaterializationProvider`), on app start for `today..+AppConstants.planMaterializeHorizonDays` (before `RearmPlanReminders`), and inside the killed-app foreground poller for today. **Editing/deleting** a recurring occurrence offers scope: *this day only* (edits the single row / tombstones it via `PlanEntries.skipped`) vs *all events* (edits the template through `SavePlanTemplate.update`, which clears pristine future rows and re-materialises them; series delete via `DeletePlanTemplate` keeps past/done days as history). `PlanTemplates` is included in backup (`BackupDao` + `BackupService`). Chatbot recurrence support is a flagged follow-up.
- **Streak freeze** — buyable with points (`AppConstants.streakFreezeCost`/`maxStreakFreezes`), stored in `UserStats.streakFreezes` (schema v5). `BuyStreakFreeze` use case (deduct + increment); `StreakCalculator` is now freeze-aware: `effectiveStreak` treats the streak as alive while missed days ≤ freezes (read-only), and `maintain(stats, now)` consumes freezes for missed days (advancing `lastCompletionDate` to yesterday) or resets a broken streak. `MaintainStreak` runs in `AppBootstrap.onAppStart` (after the overdue sweep, before re-arm). Buy UI: `StreakFreezeCard` in Statistics, or the chatbot's `buy_streak_freeze` tool. Included in backup.

### Motion / animation
- **`lib/core/theme/app_motion.dart`** — central motion tokens (`AppMotion.fast/medium/page/celebrate` durations, curves) plus `FadeScalePageTransitionsBuilder` (fade + subtle scale). Wired app-wide in `AppTheme.pageTransitionsTheme` for Android/desktop; **iOS deliberately keeps the Cupertino transition** so the edge swipe-back gesture survives. Navigation animates with zero call-site changes (routes stay plain `MaterialPageRoute`).
- **Celebration** (`lib/shared/widgets/celebration.dart`) — dependency-free (no Lottie/confetti package): a `CustomPainter` confetti burst + checkmark pop + "+N" points fly-up. Fired via Riverpod `celebrationProvider` (`ref.read(celebrationProvider.notifier).celebrate(points:)`) so any code can trigger it without a `BuildContext` near the overlay; `CompleteTask` success sites in `quadrant_tasks_screen` and `task_detail_screen` call it. The single `CelebrationOverlay` is mounted in `app.dart`'s `MaterialApp.builder` (above `AmbientBackground`); **idle cost is near-zero** — it paints nothing until an event, gated by `_controller.isAnimating`.
- **`DepthCard`** is now stateful: tappable cards gently scale to 0.97 on press (`AnimatedScale`, `AppMotion.fast`) — only the pressed card animates, so lists stay light. `DepthButton` keeps its own press-down effect.
- **Keep it light**: prefer these tokens + implicit animations (`AnimatedScale`/`AnimatedSwitcher`); avoid per-frame `setState` on long lists and heavy animation packages.

### Core conventions
- **Result type**: repositories/use cases return `Result<T>` (`Success` | `FailureResult`) from `lib/core/utils/result.dart` for expected error paths; raw `Exception`s only for bugs. Pattern-match with `switch` or `.fold()`.
- **Single database**: one `AppDatabase` (`lib/core/database/app_database.dart`) with tables + DAOs. Repositories talk to DAOs only. Singleton tables (`UserStats`, `app_settings`) use a fixed `id = 1` row created on first access.
- **Cross-feature side effects** (award points, schedule notifications) live in **use cases**, never in repositories — e.g. `CompleteTask` coordinates task + gamification + notifications.
- **Dependency injection**: everything flows through providers in `lib/core/providers/core_providers.dart` (`databaseProvider`, `secureStorageProvider`, `clockProvider`). Use `clockProvider` / `now:` params instead of `DateTime.now()` so time logic is testable.
- **Business rules** (point ranges, history caps, penalty = `points ~/ 2`, reminder limits) are centralized in `lib/core/constants/app_constants.dart`.

### Notable cross-feature flows
- `CompleteTask` (tasks/usecases): mark complete → award points → advance streak → cancel reminders → prune history (cap 100).
- `ProcessOverdueTasks` (tasks/usecases): run on app start (`AppBootstrap.onAppStart`); applies the deadline-miss penalty exactly once (guarded by `Tasks.penaltyApplied`), flooring total points at 0.
- `RedeemReward` (rewards/usecases): checks affordability → deducts points → records redemption (cap 50).
- **Backup export/import** (`features/backup`): `BackupService` (`data/backup_service.dart`) serialises **all content tables** to a portable JSON document and restores it — the only way to move data between devices since the app is local-first (PRD §6.10). It reads/replaces via the dedicated `BackupDao` (`core/database/daos/backup_dao.dart`, `@DriftAccessor` over Tasks/Reminders/Subtasks/Rewards/RewardRedemptions/UserStats/AchievementUnlocks), whose `replaceAll` runs in a **transaction** (clears then re-inserts; tasks before reminders/subtasks for the FK). `DateTime`s are stored as `millisecondsSinceEpoch` ints; the doc carries an `app: "antimager"` marker + `formatVersion` and import rejects anything else (`ValidationFailure`). **Excluded on purpose**: `app_settings` (device prefs) and the secret AI key (secure storage). UI lives in Settings → Data (`_exportData` writes a temp file then `share_plus`; `_importData` confirms, picks via `file_picker`, restores, then calls `rearmRemindersProvider()` so restored reminders re-schedule). Round-trip tested in `test/features/backup/backup_service_test.dart`. **Adding a table?** also add it to `BackupDao` + the JSON mappers or it won't be backed up.
- Chatbot: `SendChatMessage` builds context from **active tasks, today's plan, and read-only progress/statistics + rewards** (`TaskContextBuilder`): gamification `UserStats`, `GetWeeklyStatistics`, rewards list + redemption history, plus **level (`LevelService`), streak freezes owned + cost, achievements unlocked/total + the nearest still-locked one, a streak-at-risk note when no task is done yet today, and tasks completed in the last 7 days** — so the assistant can answer "how am I doing?" / "what can I redeem?" and nudge the user. It then calls the on-device `AiChatService` resolved for the selected provider (`GeminiChatService` / `OpenAiChatService` / `AnthropicChatService`) — direct HTTPS REST calls, no backend. Only the most recent `AppConstants.maxChatHistoryMessages` turns are sent (`SendChatMessage.boundedHistory`, which also drops a leading assistant message) so token cost stays bounded as the persisted history grows. Reads provider + model from settings and the API key from secure storage; returns `AiNotConfiguredFailure` when unset (PRD §6.5).

**Secure storage**: `flutter_secure_storage` holds the AI API key only (key `ai_api_key`). The non-secret provider choice lives in the `app_settings` table — the key never travels in an `AppSettings` value object.

**Chatbot (on-device, no backend)**: the AI assistant calls the AI providers **directly from the device** over HTTPS — there is no server to run. One `AiChatService` impl per provider (`GeminiChatService`, `OpenAiChatService`, `AnthropicChatService`); `aiChatServiceProvider` resolves the right one from the selected `AiProvider`. The user's API key (secure storage) goes straight to the provider. Selectable models per provider live in `lib/features/settings/domain/ai_catalog.dart` — these are each provider's **own REST model ids** (Gemini `:generateContent`, OpenAI chat completions, Anthropic Messages API e.g. `claude-sonnet-4-6`). Settings → AI Assistant asks only for provider + model + key. No server or backend is involved.

**Chatbot tool calling**: the assistant can manage tasks, rewards, the daily plan, and one gamification action via function calling. Tools are provider-agnostic `AiTool`s (`chatbot/domain/entities/ai_tool.dart`), grouped into four sets each with their own executor + `toolNames`:
- `TaskChatTools` (`chatbot/domain/task_chat_tools.dart`): `create_task`/`update_task`/`delete_task`/`complete_task`/`set_subtask`. create → `CreateTask`, update → `UpdateTask` (so reminders schedule/reschedule), delete → `TaskRepository`, **complete → `CompleteTask`** (awards points, advances streak, spawns the next recurring occurrence; then runs the injected optional `EvaluateAchievements` so badges unlock as via the UI), **set_subtask → `TaskRepository.setSubtaskDone`** (check off/re-open one existing checklist item). create/update also accept **`recurrence`** (none/daily/weekly/monthly) and **`subtasks`** (checklist titles — on update it replaces the checklist via `TaskRepository.replaceSubtasks`).
- `RewardChatTools` (`reward_chat_tools.dart`): `create_reward`/`update_reward`/`delete_reward`/`redeem_reward` (redeem → `RedeemReward`; the rest → `RewardRepository`).
- `PlanChatTools` (`plan_chat_tools.dart`): `create_plan_entry`/`update_plan_entry`/`delete_plan_entry`/`complete_plan_entry` (the first three through the daily-plan use cases; **complete → `SetPlanEntryDone`**, which cancels the entry's reminder). Times as `HH:mm`, date defaults to today.
- `GamificationChatTools` (`gamification_chat_tools.dart`): `buy_streak_freeze` → `BuyStreakFreeze` (spends points; the only mutating gamification action — points/level/streak/achievements are otherwise read-only context).

`SendChatMessage` merges all four tool sets and routes `onToolCall` by each set's `toolNames`. Executors are unit-tested (`task_chat_tools_test.dart`, `reward_chat_tools_test.dart`, `plan_chat_tools_test.dart`). Each `AiChatService` runs its own bounded agentic loop translating `AiTool`s to the provider format (OpenAI `tools`/`tool_calls`, Anthropic `tool_use`/`tool_result`, Gemini `functionDeclarations`/`functionCall`/`functionResponse` with role `user`) and calls back `onToolCall` until the model returns final text. Task/plan/subtask **ids and the current local date/time are included in the system context** (`TaskContextBuilder`, which takes `now`) so the model can target edit/delete/complete and resolve relative dates; each task line also lists its **recurrence, checklist (with subtask ids), and an `[OVERDUE]` flag** so the model can see and change them. The provider wire formats can't be runtime-tested without keys.

**Chatbot message rendering**: `ChatBubble` (`chatbot/presentation/widgets/chat_bubble.dart`) renders **assistant** replies as Markdown via `gpt_markdown` (so `**bold**`, italics, lists, headings, code, tables display formatted), while the **user's** own messages stay plain `Text`. The reading face mimics Claude — the same serif (`GoogleFonts.notoSerif`, `height: 1.5`) for both assistant replies and user messages, matching the composer `TextField` in `chat_screen.dart`. `google_fonts` fetches faces on first use and caches them (no extra cost — the chat already needs the network); to go fully offline, bundle the fonts as assets in `pubspec.yaml` instead.

**Chatbot conversation state / UX** (`ChatController` + `chat_screen.dart`): the conversation is **persisted on-device** via `ChatHistoryRepository` (over the `ChatMessages` table / `ChatDao`) so it survives restarts — loaded on controller creation, each user message + assistant reply appended, and cleared by "New conversation" (`reset()`). It's device-local conversational data, **deliberately excluded from backup** (like `app_settings`). The empty state shows tappable suggested-prompt chips (`chatSuggest*` ARB keys). While a reply is in flight the send button becomes a **Stop** button (`stop()` bumps a `_generation` counter so a late reply from an abandoned request is dropped — the HTTP call isn't truly cancelled), and on failure a **Retry** button re-requests the last user turn via `retry()` (re-runs `_run` on the existing messages without re-typing).

**Drift schema**: currently `schemaVersion = 9`. Bump it and add an `onUpgrade` step in `app_database.dart` whenever you change a table (v2 added `aiModel` to `app_settings`; v3 dropped the unused `aiBackendUrl` via `TableMigration`; v4 added `Tasks.recurrence`, the `Subtasks` checklist table, and the `AchievementUnlocks` table; v5 added `UserStats.streakFreezes`; v6 added the `PlanEntries` daily-plan table; v7 added `PlanEntries.reminderFired`; v8 added the `ChatMessages` table for the persisted chatbot conversation; v9 added the `PlanTemplates` recurring-plan table plus `PlanEntries.templateId`/`PlanEntries.skipped`). Re-run `dart run build_runner build` after table edits.

**Notifications**: `flutter_local_notifications` behind the `NotificationScheduler` port (`features/notifications/domain`) — local only, works offline. Initialized in `AppBootstrap.createOverrides` (timezone + plugin + runtime permission request). Default reminder 1 h before deadline; up to 3 custom reminders per task — editable on the task form (`_RemindersEditor`) and via the chatbot's `reminders` tool arg. Create goes through `CreateTask`, edits through `UpdateTask`; both delegate reminder build+schedule to `TaskReminderService` (the one place that owns the default-1h + custom set and keeps DB rows ↔ OS notifications in sync). **Scheduled-reminder gotchas** (immediate `show()` works but `zonedSchedule()` doesn't is the classic symptom): (1) **Reminder delivery (dual path)** — many OEMs silently drop AlarmManager (`zonedSchedule`) alarms while immediate `_plugin.show()` (the overdue path) always works. So `LocalNotificationScheduler.scheduleReminder` fires reminders **two ways**: (a) an **in-app Dart `Timer`** (`_timers` map, keyed by notification id) that calls `_plugin.show()` at the reminder time — the reliable path while the app process is alive, mirroring the overdue notification; (b) `zonedSchedule` as a backstop for when the app is killed (exact first, fall back to `inexactAllowWhileIdle`; each attempt guarded by try/catch **and** a 5s `.timeout` so it never throws/hangs — a scheduling throw used to hang the Save button). Timers don't survive process death, so `RearmReminders` (in `onAppStart`, after the overdue sweep) re-schedules every still-future reminder of active tasks; `cancel`/`cancelForTask` clear timers too. The form's `_submit` is also wrapped in try/catch. Bootstrap calls `requestExactAlarmsPermission()`. (3) **Closed-app delivery** — `ReminderForegroundService` (`flutter_foreground_task`) runs a persistent-notification foreground service whose **background isolate** (`_ReminderTaskHandler`, entry point `startReminderService`) polls the DB every 30s (`TaskDao.dueReminders` join on active tasks), `show()`s any reminder whose time has passed, then deletes it (`deleteReminderById`) so it fires once. This is the only path that survives the app being killed/removed from recents on OEMs that drop AlarmManager. Configured in `AppBootstrap.createOverrides` (`.init()`), started in `onAppStart` (`.start()`, must be from foreground). The persistent notification is unavoidable (Android requirement for a foreground service). The background isolate opens its **own** `AppDatabase()` on the same SQLite file. Manifest: `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_DATA_SYNC` + `WAKE_LOCK` and the `com.pravera.flutter_foreground_task.service.ForegroundService` (`foregroundServiceType="dataSync"`). `flutter_foreground_task` trips the same harmless KGP build warning as any KGP plugin — keep it, it's essential. (2) **Timezone** — `AppBootstrap.createOverrides` only calls `tz_data.initializeTimeZones()`; it deliberately does *not* resolve/set the device's local zone, because `tz.TZDateTime.from(remindAt, tz.local)` preserves the absolute instant and so `zonedSchedule` timing is correct regardless of `tz.local`. (Don't re-add `flutter_timezone` for this — it gave no functional benefit here and tripped the Kotlin-Gradle-Plugin build warning; it would only matter for component-built `TZDateTime`s.) (3) **OEM** — aggressive battery optimization can still drop alarms; the user may need to allow "Alarms & reminders" and disable battery restriction for the app.

### Android build config (required by notifications)
- `android/app/build.gradle.kts`: **core library desugaring enabled** (`isCoreLibraryDesugaringEnabled = true` + `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")`) — `flutter_local_notifications` won't build without it. `minSdk` is floored at 26 (PRD §2).
- `AndroidManifest.xml`: declares `POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, plus the plugin's `ScheduledNotificationReceiver` / `ScheduledNotificationBootReceiver` / `ActionBroadcastReceiver`. For the closed-app reminder foreground service it also declares `FOREGROUND_SERVICE` + `FOREGROUND_SERVICE_DATA_SYNC` + `WAKE_LOCK` and the `flutter_foreground_task` `ForegroundService` (`foregroundServiceType="dataSync"`). `AppBootstrap` requests `POST_NOTIFICATIONS` at runtime (Android 13+) or reminders silently never fire.

### Networking (AI)
- `INTERNET` is declared in the **main** manifest (needed for release; debug/profile manifests add it for dev) — required for the on-device AI calls.
- The AI assistant calls providers directly over **HTTPS**, so no cleartext config is needed. A "Network request failed" message is a `SocketException`/`ClientException` mapped to `NetworkException` (no connectivity), distinct from `AiProviderFailure` (provider returned an error, e.g. a bad key or no model access).

**Navigation / screens**:
```
Home (Dashboard)
  ├── Task Board — Eisenhower Matrix (Q1 Do First, Q2 Schedule, Q3 Delegate, Q4 Eliminate)
  ├── Reward Center — redeem points for custom rewards
  ├── Chatbot — context-aware AI chat
  ├── Statistics — weekly bar chart, quadrant distribution, streak
  └── Settings — language, dark/light mode, API key input, repeat tutorial
```

**Data model highlights**:
- Task: title, description, quadrant, deadline, points value (1–10), status (Active/Completed/Archived)
- Points: earned on completion, penalty = floor(task_points / 2) when deadline missed (applied once), minimum 0
- Reward: name, description, cost (1–1000 pts); redemption history capped at 50 entries
- Completed task history capped at 100 entries (oldest auto-deleted)
- Streak: increments when ≥1 task completed in a calendar day; resets if a full day passes with none

**UI style**: Clean-pastel Duolingo-inspired — card depth with subtle layered shadows, "press down" button effect, confetti/checkmark animation on task completion, flame streak animation, empty states with illustrated guidance.

## Asset References

Assets in `lib/assets/` are referenced in Dart as `'lib/assets/Logo_light.png'` (include the `lib/` prefix).

Do not manually edit generated files under `android/app/src/main/res/drawable*` — always modify via `pubspec.yaml` (`flutter_native_splash:` section) and re-run `dart run flutter_native_splash:create`.

## Key Gotchas

- No Linux desktop target — for a headless run use `flutter run -d web-server` (UI only; the `dart:ffi` SQLite layer won't run on web).
- Web target does not support `flutter_native_splash`; the generate command skips `web/` automatically.
- Hot reload: press `r` in terminal; send `r\n` to stdin when driving programmatically.
- Total points can never go negative (floor at 0).
- API keys are stored in encrypted local storage and sent only to the selected AI provider — never to any other server.
