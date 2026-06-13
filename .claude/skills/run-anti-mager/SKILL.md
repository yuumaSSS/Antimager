---
name: run-anti-mager
description: Run, build, screenshot, or start the Antimager Flutter app. Use when asked to run, launch, start, build, or take a screenshot of the app.
---

Antimager is a Flutter mobile app (Android/iOS) that also runs on Linux desktop and web for local development. On a headless Linux machine the fastest path is **web** (Flutter dev server + Chromium headless screenshot) or **Linux desktop** (xvfb-run).

## Prerequisites

```bash
# Flutter 3.44+ required (already installed at /home/y3/flutter)
flutter --version

# For Linux desktop target
sudo pacman -S xorg-server-xvfb imagemagick  # or apt-get install xvfb imagemagick

# For web target — Chromium must be available
which chromium
```

## Build

```bash
cd /home/y3/Documents/Codes/flutter/anti_mager
flutter pub get
```

No code generation step needed at this stage.

## Run (agent path — web target)

Start the dev server in the background, then screenshot with Chromium headless:

```bash
# 1. Start Flutter web server
flutter run -d web-server --web-port 8080 &
FLUTTER_PID=$!

# 2. Wait for it to be ready
until curl -sf http://localhost:8080 > /dev/null; do sleep 1; done

# 3. Screenshot with Chromium headless
chromium --headless --no-sandbox --disable-gpu \
  --screenshot=/tmp/antimager.png \
  --window-size=390,844 \
  http://localhost:8080

# 4. View screenshot
xdg-open /tmp/antimager.png   # or: display /tmp/antimager.png

# 5. Stop dev server
kill $FLUTTER_PID
```

Screenshot lands at `/tmp/antimager.png`.

## Run (agent path — Linux desktop target)

```bash
cd /home/y3/Documents/Codes/flutter/anti_mager

# Launch in virtual display, take screenshot after 5s, then kill
xvfb-run -a -s "-screen 0 390x844x24" \
  bash -c 'flutter run -d linux &
           sleep 5
           import -window root /tmp/antimager_desktop.png
           kill %1'
```

Screenshot lands at `/tmp/antimager_desktop.png`.

## Run (human path)

```bash
flutter run -d linux       # opens a native window on your desktop
flutter run -d chrome      # opens in Chrome browser
flutter run -d android     # requires connected device or emulator
```

Press `r` for hot reload, `R` for hot restart, `q` to quit.

## Test

```bash
flutter test
```

## Regenerate splash (after changing logo or colors)

```bash
dart run flutter_native_splash:create
```

Config ada di bagian `flutter_native_splash:` di `pubspec.yaml`.
- `color` / `color_dark` — background splash light/dark
- `image` / `image_dark` — logo yang digunakan (`Logo_transparent.png`)
- `android_12` — config khusus Android 12+ (adaptive icon splash)

## App structure

```
lib/
  main.dart        — App entry point, ThemeMode.system, home: MyHomePage
  assets/
    Logo_light.png
    Logo_dark.png
    Logo_transparent.png   ← dipakai oleh native splash
android/app/src/main/res/
  drawable/            — splash light (generated)
  drawable-night/      — splash dark (generated)
  drawable-v21/        — splash light Android 21+ (generated)
  drawable-night-v21/  — splash dark Android 21+ (generated)
  values-v31/styles.xml        — Android 12 splash config (generated)
  values-night-v31/styles.xml  — Android 12 dark splash (generated)
ios/Runner/
  Assets.xcassets/LaunchImage.imageset/  — iOS splash (generated)
```

## Gotchas

- **Jangan edit file generated** di `android/app/src/main/res/drawable*` secara manual — selalu ubah via config `pubspec.yaml` lalu jalankan ulang `dart run flutter_native_splash:create`.
- **Asset path di Dart code**: file di `lib/assets/` direferensikan sebagai `'lib/assets/Logo_light.png'` (sertakan prefix `lib/`).
- **Web tidak didukung** oleh `flutter_native_splash` — perintah generate akan skip folder `web/` secara otomatis.
- **`flutter run -d linux` crash tanpa display** — selalu wrap dengan `xvfb-run -a` di environment headless.
- **Hot reload** bekerja di semua target; kirim `r\n` ke stdin proses flutter jika driving secara programatik.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `No supported devices found` | Jalankan `flutter devices` — gunakan `-d linux`, `-d web-server`, atau `-d chrome` |
| Splash tidak muncul di Android | Pastikan `dart run flutter_native_splash:create` sudah dijalankan setelah ubah config |
| `Unable to load asset: lib/assets/...` | Jalankan `flutter pub get` dan pastikan `lib/assets/` ada di bagian `flutter: assets:` di `pubspec.yaml` |
| `xvfb-run: error: Xvfb failed to start` | Xvfb lain mungkin berjalan; gunakan `xvfb-run -a` (auto display number) |
