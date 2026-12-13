# Antimager

<p align="center">
  <img src="lib/assets/Logo_icons.png" width="120" alt="Antimager Icon">
</p>

> Carpe Diem — gamified task prioritisation with the Eisenhower Matrix.

Antimager helps you decide **what to do first** by sorting tasks into the four
Eisenhower quadrants, then keeps you motivated with a light gamification layer
(points, rewards, streaks) and an optional on-device AI assistant. It's
**local-first**: all your data stays on the device — no account, no login, no
cloud sync.

## Download & install (Android)

Antimager ships as an Android APK on the **[Releases](../../releases)** page.

1. Open the latest release and, under **Assets**, download
   `Antimager-v<version>.apk` (if per-architecture builds are provided instead,
   pick `-arm64-v8a` for most modern phones).
2. Open the downloaded file on your phone. If asked, allow installing apps from
   this source (Android may route you to *Settings → Apps → Special access →
   Install unknown apps*).
3. Tap **Install**, then open Antimager.

**Requirements:** Android 8.0 (API 26) or newer.

No account and no internet connection are required — everything runs on-device.
The AI assistant is optional and only needs a key if you want to use it (see
below).

> **iOS:** there is no prebuilt download. Build from source with Xcode
> (minimum iOS 14) — see [Build from source](#build-from-source).

## Features

- **Eisenhower board** — four quadrants (Do First / Schedule / Delegate /
  Eliminate); create, edit, complete, and delete tasks with optional deadlines.
  **Drag & drop** a task to move it between quadrants, **search/filter/sort**
  across everything, and an **agenda** view groups tasks by day (overdue, today,
  tomorrow, this week…).
- **Recurring tasks & checklists** — make a task repeat **daily / weekly /
  monthly** (the next occurrence is created automatically on completion), and
  break a task down with a **subtask checklist**.
- **Daily Plan** — build a beautiful **time-blocked schedule** (start/end in
  hours & minutes, colour, note) for any day, on a weekly date strip with a
  progress ring and a visual timeline. Plan by hand or let the AI coach do it.
- **Plan locations (Google Maps)** — give any plan block a **place**: pick a
  point on the native **Google Map** (tap to drop the pin, search a place, or
  tap *My location* to use GPS), and the address fills in automatically
  (reverse-geocoded, editable). The location shows on the timeline card,
  travels in your backup, and is part of the chatbot context so the assistant
  can set it too. **Hold (long-press) a located plan card to open the place
  straight in the Google Maps app.** *(Search and reverse-geocode use the
  device's free platform geocoder — only the Maps SDK key is needed; see
  [Maps setup](#maps--location-setup).)*
- **Plan links** — attach a **URL** to any plan block (meeting link, document,
  ticket…). It shows on the timeline card and **double-tapping the card opens
  it** in the browser or matching app. The assistant can set it too (`link` on
  create/update), and it travels in your backup.
- **Repeating plans & habits** — make a plan block **repeat daily, weekly on
  chosen weekdays, or monthly** — every N days/weeks/months, with an optional
  end date (like Google Calendar). It then shows up automatically on every
  matching day with its own reminder. Edit or delete **just this day, this and
  all following days, or the whole series** — perfect for building habits
  (classes, work shifts, study blocks).
- **Gamification** — earn 1–10 points per completed task; lose half (rounded
  down) when a deadline is missed (applied once); points never go below 0. Climb
  **levels/ranks** and unlock **achievements** (task, points and streak
  milestones).
- **Rewards** — define custom rewards (1–1000 pts) and redeem them; redemption
  history capped at 50.
- **Reminders** — local notifications: a default 1 h before the deadline plus
  up to 3 **custom reminders you set on the task form**, with **"Mark done" and
  "Snooze 1 h" action buttons** right on the notification, alongside deadline-miss
  penalty alerts. A lightweight background service keeps reminders firing **even
  when the app is closed**. Works offline.
- **Streaks & weekly stats** — daily streak earned by completing at least
  **90%** of today's Daily Plan blocks, with an animated flame and a buyable
  **streak freeze** (50 pts, up to 3 stockpiled) to survive a missed day, plus
  a **7-day daily-plan completion bar chart**, **weekly plan completion rate**,
  and points earned this week.
- **Celebrations** — confetti, a checkmark pop, a "+N" points fly-up, and a
  short sound/haptic when you complete a task or finish a tracker.
- **Progress trackers** — break long-running goals into a **checklist of
  milestones** and tick them off one by one, so you never lose track of where you
  are: a **student** can follow study progress (*"Read Biology textbook"* with an
  item per chapter), or you can lay out the concrete **steps** of a project. Give
  each tracker a category and its checklist items, then check them off as you go —
  the progress bar, ring and percentage fill up (shown as a plain *"3/8"* too), and
  ticking the last item is celebrated. Trackers travel in your backup and the AI
  assistant can see them.
- **Health & AI meal plan** — enter your body profile (gender, height, weight)
  to compute your **BMI and WHO category** (Underweight / Normal / Overweight /
  Obese), and let the configured AI generate a **3-meal daily plan** (breakfast,
  lunch, dinner) with estimated **calories (kcal) and macros** (protein, carbs,
  fat) plus daily totals. Opt into **device location** so dishes match your
  local cuisine (resolved to a coarse city/region name on-device). Swap any meal
  or regenerate the plan via the Health tab or by asking the AI coach. Travels
  in your backup.
- **AI assistant** — chat with Gemini / OpenAI / Anthropic using your own API
  key, on-device. It sees your active tasks (with reminders, recurrence and
  checklists), your plan for **today and the coming week** (so it can answer
  *"what's my schedule tomorrow?"* and plan other days), your **progress
  trackers**, your **health BMI profile & meal plan**, and full progress (points,
  **level/rank, achievements, streak, streak freeze**) and rewards, and can
  **create, edit, delete and complete tasks, manage checklists & recurrence,
  build daily-plan blocks (including repeating habits — daily / weekly on chosen
  weekdays / monthly, every N periods, edited for this day, this-and-following,
  or the whole series), manage and redeem rewards, update your daily meal plan,
  and buy a streak freeze** for you — and answer questions about your points,
  streak and stats. The **conversation is saved on-device** (it survives
  restarts; tap "New conversation" to clear it), with tappable suggested prompts, a
  **Stop** button while replying and **Retry** on failure. Replies render as
  Markdown; long-press any message to copy it. Save **multiple API keys** (each with
  its own provider + model) and select / edit / delete them.
- **Backup & restore** — export all your data to a portable **JSON** file and
  import it on another device (**Settings → Data**); device settings, the AI
  key and the chat history are deliberately excluded.
- **Polished UI** — a **"Duolingo Tactile × Clean Productivity"** design system:
  calm cloud-gray (light) and deep slate-navy (dark) canvases, crisp outlined
  tactile cards and buttons with a subtle bottom lip, friendly **Nunito**
  typography, smooth staggered entrance animations, a floating **horizontal
  navigation wheel** across all 8 tabs, light/dark themes, and an **interactive
  first-run guided tour** you can skip or replay.
- **5 languages** — English, Indonesian, 中文, 日本語, العربية (Arabic renders
  right-to-left). Pick yours in **Settings → Language**.

## Privacy

- **Local-first.** Tasks, rewards, points, streaks, and settings live only on
  your device. There is no account, server, or cloud sync.
- **The only outbound network calls are to the AI provider you choose**, and
  only when you use the assistant — your messages and active-task context are
  sent directly with your own API key over HTTPS, never to any other server.
- Your API keys are kept in the device's encrypted secure storage.

## AI assistant setup (optional)

The assistant calls AI providers **directly from your device** — there is no
server to run. In the app: **Settings → AI Assistant**, add an API key (give it
a label, pick a provider and model), and select it as active. You provide the
key; Antimager only sends it to that provider.

- **Multiple keys** — save several keys and **select / edit / delete** them;
  each remembers its own provider + model, and the active key drives the chat.
- **Providers** — Google Gemini, OpenAI, Anthropic (Claude).
- **Models** — curated text/chat & tool-calling models per provider (defined in
  [`lib/features/settings/domain/ai_catalog.dart`](lib/features/settings/domain/ai_catalog.dart)):
  - **Google Gemini:** `gemini-3.8-flash` (default), `gemini-4-hydrogen`,
    `gemini-4-neon`, `gemini-4-carbon`, `gemini-3.6-flash`,
    `gemini-3.5-flash-lite`, `gemini-3.1-pro-preview`, `gemini-2.5-flash-lite`.
  - **OpenAI:** `gpt-6-luna` (default), `gpt-6.1-terra`, `gpt-6.2-sol`,
    `gpt-6.3-astra`.
  - **Anthropic:** `claude-sonnet-5-5` (default), `claude-haiku-5-5`,
    `claude-opus-5-5`, `claude-fable-5-2`, `claude-sonnet-4-6`,
    `claude-haiku-4-5`, `claude-opus-4-8`, `claude-opus-4-7`, `claude-opus-4-6`.
  Image, video, audio/realtime/live, TTS, and embedding models are excluded on
  purpose — only text chat/tool-calling models needed by the Coach and Health
  meal planner are listed. A model only works if your key has access to it.
- **What it can do** — answer questions about your tasks, progress, trackers,
  health profile and rewards, and **act via chat**: manage tasks (e.g. *"Add
  'Pay electricity' to Do First, 6 points, due tomorrow 5pm, repeat monthly,
  remind me at noon"*, *"Move the report to Schedule"*, *"Add a checklist to the
  launch task"*), build your **daily plan** — for today **or any other day** it
  can see (the coming week is in its context) — (*"Plan my day: deep work 9–11,
  gym at 6pm"*, *"What's on my schedule tomorrow?"*) including **repeating
  habits** (*"Schedule a workout at 7am every Mon/Wed/Fri"*, *"Move my class to
  10am from next week"*, *"Delete the reading habit entirely"*), with a
  **place** (*"…at Senayan gym"* — pinned on the map) or a **link** (*"add the
  Meet link to my standup"*), manage rewards (*"Create a 'Movie night' reward
  for 200 points"*, *"Redeem my coffee reward"*), generate or adjust your
  **Health meal plan** (*"Swap my lunch for something high-protein"*), mark
  things done (*"Complete the gym task"*) or buy a streak freeze, or ask
  *"How's my streak this week?"*. It reads your stats and can't change points
  directly — those come from completing tasks.
- **Where to get a key** — from your chosen provider's own console (Google AI
  Studio, OpenAI, or Anthropic). Usage is billed by that provider, not by
  Antimager.

If no key is configured the assistant simply shows a prompt to add one; every
other feature works without it.

---

## Build from source

For contributors, or to build your own binary.

**Prerequisites:** the [Flutter SDK](https://docs.flutter.dev/get-started/install)
3.44+ (Dart `^3.12.0`, tested with Flutter 3.50.3 / Dart 3.14.3) available on
your `PATH` or managed via [FVM](https://fvm.app/).

```bash
flutter pub get
dart run build_runner build      # generate Drift code (after any table/DAO edit)
flutter run -d android           # on a connected device or emulator
```

> **Using FVM:** prefix `flutter` / `dart` commands with `fvm` (after pinning a
> version with `fvm use <version>`), or invoke a cached SDK directly with
> `fvm spawn <version> <command>` (e.g. `fvm spawn 3.50.3 test`).

### Android

Build a release APK (output is renamed by version in
`android/app/build.gradle.kts`):

```bash
flutter build apk --release
# output: build/app/outputs/flutter-apk/Antimager-v<version>.apk

flutter build apk --release --split-per-abi
# output: build/app/outputs/flutter-apk/Antimager-v<version>-<abi>.apk
#         (e.g. Antimager-v1.0.0-arm64-v8a.apk)
```

### iOS

iOS builds need macOS with Xcode (minimum iOS 14). Open `ios/Runner.xcworkspace`
in Xcode to configure signing (Signing & Capabilities → your Apple team), then
build/archive there, or from the CLI:

```bash
flutter build ipa --release
# output: build/ios/ipa/*.ipa  (then distribute via TestFlight / Ad Hoc)
```

A signing identity / Apple developer account is required to install on a device;
there is no unsigned sideload equivalent to Android's APK.

Lint, test, and regenerate the splash / icons:

```bash
flutter analyze
flutter test
dart run flutter_native_splash:create
dart run flutter_launcher_icons
```

`INTERNET` permission is declared in the main manifest (needed for the AI
calls); all AI calls use HTTPS, so no cleartext config is required.

### Maps / location setup

The daily-plan location picker uses the **native Google Maps SDK**
(`google_maps_flutter`), which needs an API key with **Maps SDK for
Android/iOS** enabled (map loads are free/unlimited; only those two SDKs need
enabling — Geocoding/Geolocation/Places stay disabled, since search and the
address auto-fill use the device's free platform geocoder via `geocoding`).

The key is injected at build time and never committed:

- **Android** — copy `android/secrets.properties.example` to
  `android/secrets.properties` (gitignored) and set `MAPS_API_KEY=…`; the
  `secrets-gradle-plugin` injects it into the manifest. A fresh checkout still
  builds without one (the map just renders blank).
- **iOS** — copy `ios/Runner/Secrets.plist.example` to
  `ios/Runner/Secrets.plist` (gitignored, add it to the Runner target in
  Xcode).

Location permissions (`ACCESS_FINE_LOCATION` / `NSLocationWhenInUseUsageDescription`)
are declared for the **My location** button and are requested at runtime.

### Tech stack

| Layer            | Choice                                            |
| ---------------- | ------------------------------------------------- |
| Framework        | Flutter (Dart `^3.12.0`)                          |
| State management | Riverpod (`flutter_riverpod`)                     |
| Local database   | Drift (SQLite, schema v17 — 16 tables, 10 DAOs)   |
| Secure storage   | `flutter_secure_storage` (AI API keys)            |
| Notifications    | `flutter_local_notifications` + `timezone`; `flutter_foreground_task` (closed-app reminders) |
| Charts           | `fl_chart`                                        |
| AI               | Direct REST to Gemini / OpenAI / Anthropic (no backend) |
| Typography & chat | `google_fonts` (Nunito UI + Claude-like serif chat) + `gpt_markdown` |
| Backup           | `share_plus` + `file_picker` (JSON export / import) |
| Maps / location  | `google_maps_flutter` + `geolocator` + `geocoding` (daily-plan locations & Health opt-in local cuisine); `url_launcher` (open in Maps app / plan links) |
| Onboarding tour  | `showcaseview` (13-step interactive guided tour)  |
| Icons / splash   | `flutter_launcher_icons`, `flutter_native_splash` |

### Architecture

Feature-first **Clean Architecture**. Each feature under `lib/features/<f>/`
has `domain/` (pure entities, repository contracts, services, use cases),
`data/` (Drift-backed repositories + mappers), and `presentation/`
(Riverpod providers, screens, widgets). Shared infrastructure lives in
`lib/core/` (single `AppDatabase`, `Result<T>` error handling, theme, constants,
providers) and reusable tactile UI primitives live in `lib/shared/`.
Full product spec: [`prd.txt`](prd.txt).

```
lib/
├── app/                 # root app + 8-tab horizontal NavWheel shell (hosts the guided tour)
├── core/                # database (Drift, schema v17), theme (Nunito), constants, error/Result, providers, bootstrap
├── shared/widgets/      # DepthCard/Button, GlassContainer (tactile panels), pickers, PopIn, EmptyState, Celebration
└── features/
    ├── tasks/           # Eisenhower board, CRUD, recurring, subtasks, search, agenda, reminders
    ├── daily_plan/      # time-blocked daily schedule, recurring plans (habits), map locations, links, streak sync
    ├── gamification/    # points, daily-plan streak, level/rank, streak freeze
    ├── achievements/    # badge catalogue + unlock tracking
    ├── rewards/         # custom rewards + redemption
    ├── statistics/      # weekly plan bar chart, weekly completion rate, streak & level dashboard
    ├── tracker/         # long-running progress trackers with milestone checklists
    ├── health/          # BMI profile, optional local-cuisine locality resolver, AI 3-meal planner
    ├── chatbot/         # on-device AI assistant + task / reward / plan / gamification / health tools
    ├── backup/          # JSON export / import of all content tables
    ├── settings/        # theme, language, multi-key AI provider/model catalog, data backup
    ├── onboarding/      # 13-step first-run guided tour
    └── notifications/   # local notification scheduler, foreground service & action handlers
```

### Localization

Strings live in ARB files under `lib/l10n/` (`app_en.arb` is the template). To
add or change a string, edit every `app_*.arb` and run `flutter gen-l10n`
(it also runs on build). Arabic renders right-to-left automatically.

### Testing

```bash
flutter test
# or with FVM:
fvm spawn 3.50.3 test
```

Covered: pure domain logic (streak calculator incl. freezes and rollbacks, level
service, recurrence engine, AI model catalog validation), Drift-backed
integration (task completion → points, recurring respawn, overdue penalties,
daily-plan CRUD & ≥90% streak sync, recurring series/overrides & reminders,
tracker milestone checklists, achievement unlocks, buy streak freeze, Health
meal-plan generation, backup round-trip across all 14 exported datasets), the
chatbot tool executors (task / plan / reward / health tools against an in-memory
DB, bounded history & persistence), and widget tests (app smoke test, horizontal
`NavWheel`, `PlanEntryCard` gestures). Provider AI wire formats can't be tested
without real API keys.

### Platform support

Android and iOS are the product targets (Android min API 26, iOS min 14).
**Web is intentionally not supported** — the native SQLite engine uses
`dart:ffi`.

## Status

Implemented: full task / reward / gamification / stats backend + UI, recurring
tasks, subtask checklists, search/filter/sort, an agenda view and drag-and-drop
quadrant moves; a time-blocked **Daily Plan** with **repeating plans / habits**
(daily / weekly on chosen weekdays / monthly, every N periods, edited for this
day / this-and-following / the whole series), **map locations**, **links**, and
**≥90% daily-plan streak sync**; **progress trackers** (per-goal milestone
checklists you tick off); **Health & AI meal planning** (BMI profile, optional
local-cuisine locality, AI-generated breakfast/lunch/dinner with calories &
macros); levels/ranks and achievements; a buyable streak freeze; custom
reminders with closed-app delivery (foreground service) plus "Mark done"/"Snooze"
notification actions; celebratory animations (confetti / points fly-up / flame)
with sound/haptic; an on-device AI assistant with task, reward, daily-plan,
health **and** gamification tools (incl. complete task, redeem reward, buy
streak freeze, update meal plan) plus progress/stats reading, a **saved
conversation** (stop/retry, suggested prompts) and multi-key management; JSON
backup export/import; a 13-step interactive guided-tour onboarding; a tactile
Duolingo-inspired clean UI (Nunito typography, outlined depth cards, floating
8-tab horizontal nav wheel); and 5-language localization.

Not yet done (see [`prd.txt`](prd.txt) §12): API-key "Test & Save" validation,
and CSV export (JSON export already ships).

## License

Antimager is **source-available but not open source**, under the
[Antimager Personal-Use License](LICENSE). In short:

- ✅ Install and use the app **free, for personal (non-commercial) use**.
- ✅ Build from source for yourself, including platforms not distributed here
  (e.g. iOS).
- ✅ Share it for free — **as long as you credit and link back to this
  repository**.
- ❌ No commercial use of any kind.
- ❌ No modifications / derivative versions without the author's written
  permission.
- ❌ No reverse engineering of compiled builds.

This summary is informational; the [`LICENSE`](LICENSE) file is the binding text.
For commercial use or permission to modify, contact the author via this repo.
