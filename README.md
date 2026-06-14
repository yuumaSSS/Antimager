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
  Eliminate); create, edit, move, complete, and delete tasks with optional
  deadlines.
- **Gamification** — earn 1–10 points per completed task; lose half (rounded
  down) when a deadline is missed (applied once); points never go below 0.
- **Rewards** — define custom rewards (1–1000 pts) and redeem them; redemption
  history capped at 50.
- **Reminders** — local notifications: a default 1 h before the deadline plus
  up to 3 **custom reminders you set on the task form**, alongside deadline-miss
  penalty alerts. A lightweight background service keeps reminders firing **even
  when the app is closed**. Works offline.
- **Streaks & weekly stats** — daily streak, 7-day completion bar chart, and
  per-quadrant distribution donut.
- **AI assistant** — chat with Gemini / OpenAI / Anthropic using your own API
  key, on-device. It sees your active tasks (with reminders), progress and
  rewards, and can **create, edit and delete tasks and rewards, set reminders,
  and redeem rewards** for you — and answer questions about your points, streak
  and stats. Replies render as Markdown; long-press any message to copy it. Save
  **multiple API keys** (each with its own provider + model) and select / edit /
  delete them.
- **Polished UI** — Duolingo-inspired depth cards + a "liquid glass" frosted
  aesthetic (including frosted snackbars & dialogs) over a softly **animated
  ambient background**, light/dark themes, and an **interactive first-run guided
  tour** you can skip or replay.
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
- **Models** — selectable per provider (incl. lite/mini variants). A model only
  works if your key has access to it.
- **What it can do** — answer questions about your tasks, progress and rewards,
  and **act via chat**: manage tasks (e.g. *"Add 'Pay electricity' to Do First,
  6 points, due tomorrow 5pm, remind me at noon"*, *"Move the report to
  Schedule"*, *"Delete the gym task"*) and rewards (*"Create a 'Movie night'
  reward for 200 points"*, *"Redeem my coffee reward"*), or ask *"How's my streak
  this week?"*. It reads your stats but can't change points directly — those come
  from completing tasks.
- **Where to get a key** — from your chosen provider's own console (Google AI
  Studio, OpenAI, or Anthropic). Usage is billed by that provider, not by
  Antimager.

If no key is configured the assistant simply shows a prompt to add one; every
other feature works without it.

---

## Build from source

For contributors, or to build your own binary.

**Prerequisites:** the [Flutter SDK](https://docs.flutter.dev/get-started/install)
3.44+ (Dart 3) available on your `PATH`.

```bash
flutter pub get
dart run build_runner build      # generate Drift code (after any table/DAO edit)
flutter run -d android           # on a connected device or emulator
```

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

### Tech stack

| Layer            | Choice                                            |
| ---------------- | ------------------------------------------------- |
| Framework        | Flutter (Dart 3)                                  |
| State management | Riverpod                                          |
| Local database   | Drift (SQLite)                                     |
| Secure storage   | flutter_secure_storage (AI API keys)              |
| Notifications    | flutter_local_notifications + timezone; flutter_foreground_task (closed-app reminders) |
| Charts           | fl_chart                                           |
| AI               | Direct REST to Gemini / OpenAI / Anthropic (no backend) |
| Onboarding tour  | showcaseview (interactive guided tour)            |
| Icons / splash   | flutter_launcher_icons, flutter_native_splash     |

### Architecture

Feature-first **Clean Architecture**. Each feature under `lib/features/<f>/`
has `domain/` (pure entities, repository contracts, services, use cases),
`data/` (Drift-backed repositories + mappers), and `presentation/`
(Riverpod providers, screens, widgets). Shared infrastructure lives in
`lib/core/` (database, theme, error/Result types, providers) and reusable UI in
`lib/shared/`. See [`CLAUDE.md`](CLAUDE.md) for conventions (the `Result<T>`
type, single `AppDatabase`, use-case orchestration, the liquid-glass system).
Full product spec: [`prd.txt`](prd.txt).

```
lib/
├── app/                 # root app + bottom-nav shell (hosts the guided tour)
├── core/                # database (Drift), theme, constants, error, providers, bootstrap
├── shared/widgets/      # DepthCard/Button, GlassContainer, EmptyState, …
└── features/
    ├── tasks/           # Eisenhower board, CRUD, reminders, overdue penalties
    ├── gamification/    # points + streak
    ├── rewards/         # custom rewards + redemption
    ├── statistics/      # weekly charts
    ├── chatbot/         # on-device AI assistant + task & reward tools
    ├── settings/        # theme, language, AI keys/provider/model
    ├── onboarding/      # first-run guided tour
    └── notifications/   # local notification scheduler
```

### Localization

Strings live in ARB files under `lib/l10n/` (`app_en.arb` is the template). To
add or change a string, edit every `app_*.arb` and run `flutter gen-l10n`
(it also runs on build). Arabic renders right-to-left automatically.

### Testing

```bash
flutter test
```

Covered: pure domain logic (streak calculator), Drift-backed integration
(task completion → points/streak, overdue penalties), the chatbot tool executor
(create/update/delete against an in-memory DB), and widget render smoke tests.
Provider AI wire formats can't be tested without real API keys.

### Platform support

Android and iOS are the product targets (Android min API 26, iOS min 14).
**Web is intentionally not supported** — the native SQLite engine uses
`dart:ffi`.

## Status

Implemented: full task / reward / gamification / stats backend + UI, custom
reminders with closed-app delivery (foreground service), on-device AI assistant
with task **and** reward tools (incl. redeem) plus progress/stats reading and
multi-key management, an interactive guided-tour onboarding, liquid-glass theming
over an animated background, and 5-language localization.

Not yet done (see [`prd.txt`](prd.txt) §12): celebratory animations
(confetti / points fly-up / flame), API-key "Test & Save" validation, and the
nice-to-haves (JSON/CSV export, levels/ranks).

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
