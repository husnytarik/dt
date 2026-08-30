# Discipline Timer

A strict, gamified focus app. Pick a mission, the screen **locks**, and if you
leave the app the session **fails** — your streak resets, and with *Hardcore
Protocol* on, every XP point is burned.

## Core loop

| Mission | Length | XP (10 / min + length bonus) |
|---------|--------|------------------------------|
| ALPHA   | 25 min | ×1.1 |
| BETA    | 45 min | ×1.3 |
| OMEGA   | 60 min | ×1.5 |
| OPEN PROTOCOL | free / count-up | flat 10 / min, min. 5 min to count |

- **Complete** a session → XP awarded, session logged, day streak advances,
  daily-goal progress ticks up.
- **Leave the app** (real background) for more than a 3 s grace window, or
  long-press **HOLD TO ABANDON** → *MISSION FAILED*: streak reset (+ XP wipe if
  Hardcore is on). Brief system interruptions (Control Center, permission
  dialogs) do **not** fail the session.
- **STATS** — rank + progress, total focus time, sessions, longest / current
  streak, adjustable daily goal.
- **SESSION LOG** — the last 200 sessions grouped by day.

## Architecture

```
lib/
  main.dart / app.dart        bootstrap, portrait lock, providers, theme
  theme/                      dark neon "HUD" identity (colours, Orbitron text theme)
  data/
    models/                   PlayerStats, SessionRecord, Rank
    discipline_repository.dart the ONLY writer of persisted state (Hive box 'disciplineBox')
  logic/
    timer/                    TimerCubit — wall-clock timing, grace-period fail
    stats/                    StatsCubit — bridges the repository to the widget tree
  ui/screens, ui/widgets      HomeScreen, FocusScreen, Success/Fail, Stats, History
```

State: `flutter_bloc`. Persistence: a single Hive box; all rules (XP maths,
day-streak rollover, Hardcore wipe, history cap) live in `DisciplineRepository`.

## Running

```bash
flutter pub get
flutter run                # Android or iOS device / emulator
flutter analyze
flutter test
```

### Fonts

The HUD uses **Orbitron** via the `google_fonts` package (fetched once and
cached). To make first launch fully offline, drop `Orbitron-Regular.ttf`,
`Orbitron-Bold.ttf` and `Orbitron-Black.ttf` (OFL, from fonts.google.com) into
`assets/fonts/`, declare a `fonts:` section in `pubspec.yaml`, and switch the
theme to `fontFamily: 'Orbitron'`.

## Release

### Android
- Signing is read from `android/key.properties` (git-ignored). Keys:
  `storePassword`, `keyPassword`, `keyAlias`, `storeFile` (absolute path to the
  `.jks`). If the file is missing the release build falls back to debug signing.
- `flutter build appbundle --release`

> **Security:** the signing password shipped in this repo's history
> (`build.gradle.kts` / `key.properties`) is weak and was stored in plaintext.
> Rotate the keystore password — and, if the app is not yet published,
> regenerate the upload key — before shipping.

### iOS (needs macOS)
```bash
flutter config --enable-swift-package-manager
flutter build ipa --release
```
Portrait-only; deployment target **iOS 15**. Every iOS plugin is a Swift
Package, so there is **no `Podfile`** — the build goes through Swift Package
Manager, not CocoaPods. No ad SDK, so no ATT / SKAdNetwork setup is required.
CI: `codemagic.yaml` (`ios-smoke-nocodesign` to verify it compiles,
`ios-release` for a signed IPA).

## Store assets

Icon / splash sources live in `assets/icon/`; regenerate with
`flutter pub run flutter_launcher_icons` and `flutter pub run flutter_native_splash:create`.
Marketing art is in `Gorseller/`.
