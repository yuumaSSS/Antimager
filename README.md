# Antimager

<p align="center">
  <img src="lib/assets/Logo_icons.png" width="120" alt="Antimager Icon">
</p>

> Carpe Diem — gamified task prioritisation with the Eisenhower Matrix.

Antimager helps you decide **what to do first** by sorting tasks into the four
Eisenhower quadrants, then keeps you motivated with a light gamification layer
(points, rewards, streaks) and an on-device AI assistant. It's **local-first**: all
your data stays on the device, with no account, no login, and no cloud sync.

Full product spec: [`prd.txt`](prd.txt). Architecture & contributor guide for
AI assistants: [`CLAUDE.md`](CLAUDE.md).

## Features

- **Eisenhower board** — four quadrants (Do First / Schedule / Delegate /
  Eliminate); create, edit, move, complete, and delete tasks with optional
  deadlines.
- **Gamification** — earn 1–10 points per completed task; lose half (rounded
  down) when a deadline is missed (applied once); points never go below 0.
- **Rewards** — define custom rewards (1–1000 pts) and redeem them; redemption
  history capped at 50.
- **Reminders** — local notifications (default 1 h before deadline, up to 3
  custom per task) plus deadline-miss penalty alerts. Works offline.
- **Streaks & weekly stats** — daily streak, 7-day completion bar chart, and
  per-quadrant distribution donut.
- **AI assistant** — chat with Gemini / OpenAI / Anthropic (your own API key,
  on-device). It sees your active tasks and can **create, edit, and delete
  tasks** for you via tool calling.
- **Polished UI** — Duolingo-inspired depth cards + a "liquid glass" frosted
  aesthetic, light/dark themes, onboarding tutorial.

## Tech stack

| Layer            | Choice                                            |
| ---------------- | ------------------------------------------------- |
| Framework        | Flutter (Dart 3)                                  |
| State management | Riverpod                                          |
| Local database   | Drift (SQLite)                                     |
| Secure storage   | flutter_secure_storage (AI API key)               |
| Notifications    | flutter_local_notifications + timezone            |
| Charts           | fl_chart                                           |
| AI               | Direct REST to Gemini / OpenAI / Anthropic (no backend) |
| Icons / splash   | flutter_launcher_icons, flutter_native_splash     |

## Architecture

Feature-first **Clean Architecture**. Each feature under `lib/features/<f>/`
has `domain/` (pure entities, repository contracts, services, use cases),
`data/` (Drift-backed repositories + mappers), and `presentation/`
(Riverpod providers, screens, widgets). Shared infrastructure lives in
`lib/core/` (database, theme, error/Result types, providers) and reusable UI in
`lib/shared/`. See [`CLAUDE.md`](CLAUDE.md) for conventions (the `Result<T>`
type, single `AppDatabase`, use-case orchestration, the liquid-glass system).

```
lib/
├── app/                 # root app + bottom-nav shell + onboarding gate
├── core/                # database (Drift), theme, constants, error, providers, bootstrap
├── shared/widgets/      # DepthCard/Button, GlassContainer, EmptyState, …
└── features/
    ├── tasks/           # Eisenhower board, CRUD, reminders, overdue penalties
    ├── gamification/    # points + streak
    ├── rewards/         # custom rewards + redemption
    ├── statistics/      # weekly charts
    ├── chatbot/         # on-device AI assistant + task tools
    ├── settings/        # theme, language, AI provider/model/key
    └── notifications/   # local notification scheduler
```

## Getting started

Requires Flutter 3.44+ (installed at `/home/y3/flutter` on this machine).

```bash
flutter pub get
dart run build_runner build      # generate Drift code (after any table/DAO edit)
flutter run -d android           # or: -d chrome / -d linux for quick dev
```

Run a single test file, lint, and regenerate the splash:

```bash
flutter test test/features/gamification/streak_calculator_test.dart
flutter analyze
dart run flutter_native_splash:create
```

## AI assistant setup

The coach calls AI providers **directly from the device** — there is no server
to run. In the app: **Settings → AI Assistant**, pick a provider and model, and
paste your own API key (stored encrypted via `flutter_secure_storage`, sent only
to the chosen provider).

- **Providers**: Google Gemini, OpenAI, Anthropic (Claude).
- **Models**: selectable per provider (incl. lite/mini variants) — see
  `lib/features/settings/domain/ai_catalog.dart`. A model only works if your key
  has access to it.
- **Tools**: the coach can `create_task` / `update_task` / `delete_task` through
  function calling, e.g. *"Add 'Pay electricity' to Do First, 6 points, due
  tomorrow 5pm."*
- **Rendering**: assistant replies render as Markdown (`**bold**`, lists, code,
  tables) in a Claude-style serif face (via `gpt_markdown` + `google_fonts`);
  your own messages stay plain text.

## Build

```bash
flutter build apk --debug          # or --release
dart run flutter_launcher_icons    # regenerate launcher icons
```

`INTERNET` permission is declared in the main manifest (needed for the AI
calls). All AI calls use HTTPS, so no cleartext config is required.

## Testing

```bash
flutter test
```

Covered: pure domain logic (streak calculator), Drift-backed integration
(task completion → points/streak, overdue penalties), the chatbot tool executor
(create/update/delete against an in-memory DB), and widget render smoke tests.
Provider AI wire formats can't be tested without real API keys.

## Platform support

Android and iOS are the product targets (Android min API 26). Linux desktop is
configured for quick local dev. **Web is intentionally not supported** — the
native SQLite engine uses `dart:ffi`.

## Localization

Fully localized into **English, Indonesian, Mandarin (中文), Japanese (日本語),
and Arabic (العربية)** via `flutter_localizations` + gen-l10n (ARB files in
`lib/l10n/`). Pick the language in **Settings → Language**; Arabic renders
right-to-left. To add/adjust strings, edit `lib/l10n/app_*.arb` and run
`flutter gen-l10n`.

## Status

Implemented: full task/reward/gamification/stats backend + UI, on-device AI
coach with task tools, notifications, onboarding, liquid-glass theming, and
5-language localization.

Not yet done (see `prd.txt` §12): celebratory animations
(confetti / points fly-up / flame), API-key "Test & Save" validation, and the
nice-to-haves (JSON/CSV export, levels/ranks).
