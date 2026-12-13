---
name: run-anti-mager
description: Run, build, screenshot, or start the Antimager Flutter app. Use when asked to run, launch, start, build, or take a screenshot of the app.
---

Antimager is a Flutter mobile app (Android/iOS, minimum Android API 26 / iOS 14).
**Web is intentionally not a product target** because the local Drift SQLite database uses native `dart:ffi`.

## Prerequisites

```bash
# Flutter 3.44+ (Dart ^3.12.0), managed via FVM (e.g. 3.50.3)
fvm list
fvm spawn 3.50.3 --version
```

## Build & Code Generation

```bash
fvm spawn 3.50.3 pub get
# Regenerate Drift database / DAO code after any table or DAO edit:
fvm spawn 3.50.3 pub run build_runner build --delete-conflicting-outputs
# Regenerate localizations after editing lib/l10n/*.arb:
fvm spawn 3.50.3 gen-l10n
```

> If a project SDK is pinned with `fvm use <version>`, you can run `fvm flutter ...` and `fvm dart ...` instead of `fvm spawn <version> ...`.

## Run

```bash
fvm spawn 3.50.3 run -d android     # requires connected device or emulator
```

Press `r` for hot reload, `R` for hot restart, `q` to quit.

## Test & Analyze

```bash
fvm spawn 3.50.3 analyze
fvm spawn 3.50.3 test
```

## Regenerate Splash & Launcher Icons

```bash
fvm spawn 3.50.3 pub run flutter_native_splash:create
fvm spawn 3.50.3 pub run flutter_launcher_icons
```

Config lives in `pubspec.yaml` under `flutter_native_splash:` and `flutter_launcher_icons:`.

## App Structure

```
lib/
├── main.dart            # Entry point + bootstrap
├── app/                 # AntimagerApp + 8-tab horizontal NavWheel shell
├── core/                # Drift AppDatabase (schema v17), theme, constants, error/Result, providers
├── shared/widgets/      # DepthCard, DepthButton, GlassContainer, PopIn, Celebration, pickers
├── l10n/                # ARB localizations (en, id, zh, ja, ar)
├── assets/              # Logos & branding PNGs
└── features/
    ├── tasks/           # Eisenhower matrix board, agenda, search, recurring, subtasks
    ├── daily_plan/      # Time-blocked schedule, recurring habits, Google Maps locations, links, streak sync
    ├── gamification/    # Points, daily-plan streak (≥90%), level/rank, streak freeze
    ├── achievements/    # Badge catalogue & unlocks
    ├── rewards/         # Custom rewards & redemption history
    ├── statistics/      # Weekly plan bar chart & completion rate dashboard
    ├── tracker/         # Milestone checklist progress trackers
    ├── health/          # BMI profile, optional local-cuisine locality, AI 3-meal planner
    ├── chatbot/         # On-device AI assistant (Gemini / OpenAI / Anthropic) + tools
    ├── backup/          # Portable JSON export / import
    ├── settings/        # Theme, language, multi-key AI catalog, data backup
    ├── onboarding/      # 13-step interactive guided tour (showcaseview)
    └── notifications/   # Local reminders + foreground service + notification actions
```

## Gotchas

- **Jangan edit file generated** (`*.g.dart`, `lib/l10n/app_localizations*.dart`, atau `android/app/src/main/res/drawable*`) secara manual — selalu regenerate via `build_runner`, `gen-l10n`, atau `flutter_native_splash:create`.
- **Google Maps API key**: untuk peta lokasi di Daily Plan, salin `android/secrets.properties.example` ke `android/secrets.properties` (atau `ios/Runner/Secrets.plist` di iOS) dan isi `MAPS_API_KEY`. Tanpa key, app tetap bisa build tetapi peta tampil kosong.
- **Asset path di Dart code**: file di `lib/assets/` direferensikan dengan prefix `'lib/assets/...'`.
- **Web tidak didukung** — SQLite native (`dart:ffi`) tidak berjalan di web; jalankan di Android/iOS untuk perilaku penuh.
