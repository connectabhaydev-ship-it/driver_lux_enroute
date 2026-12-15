# Lux Enroute — Driver app

Flutter driver app for Lux Enroute. Clean Architecture + BLoC, offline-first, three flavors: **development**, **staging** and **production**.

- Knowledge base: [docs/README.md](docs/README.md). Architecture, environments, dependencies and decisions are documented there.
- Working rules (everyone follows these): [docs/project/rules.md](docs/project/rules.md)

---

## 1. Requirements

| Tool | Version |
|---|---|
| Flutter | 3.47.5 (stable) — Dart 3.13.4 |
| Android | Android SDK 37 (compile + target), AGP 9.2.1, Gradle 9.8.1 (wrapper), Kotlin 2.4.0, JDK 17+ (Gradle daemon: Adoptium JDK 25, auto-downloaded) |
| iOS | Xcode with an iOS SDK supported by Flutter 3.47; plugins via Swift Package Manager (no CocoaPods / Podfile) |
| Python 3 | Only for `tool/generate_key_mapping.py` (standard library only) |

Check with `flutter doctor -v`.

## 2. First-time setup

```bash
git clone <repo-url> && cd driver_lux_enroute

# 1. Env files: one per flavor, never committed
cp env/.env.example env/.env.development
cp env/.env.example env/.env.staging
cp env/.env.example env/.env.production
#    Fill in the real values. FLAVOR in each file must match its file name.

# 2. Packages
flutter pub get

# 3. Code generation (env classes via envied, asset/font classes via flutter_gen)
dart run build_runner build --delete-conflicting-outputs
```

Env keys (see [docs/project/environments.md](docs/project/environments.md) for the full list and how to add one):

| Key | Example | Used for |
|---|---|---|
| `FLAVOR` | `staging` | Must match the file. The app refuses to start if the native flavor and the Dart entry point differ. |
| `APP_NAME` | `Lux Enroute Stg` | Launcher label (Android + iOS) and in-app name |
| `API_BASE_URL` | `https://api-staging.example.com` | Base URL for every API call |

> Never commit `env/.env.<flavor>` and never paste key values into code, Gradle, xcconfig or plists. Values are read only through `EnvironmentConfig.instance`.

Re-run `build_runner` whenever you change an env file or add assets/fonts.

## 3. Flavors

| Flavor | App ID (Android & iOS) | Entry point | Env file |
|---|---|---|---|
| development | `com.luxenroute.driver.dev` | `lib/main_development.dart` | `env/.env.development` |
| staging | `com.luxenroute.driver` (iOS `com.luxdc.ios`), same as production | `lib/main_staging.dart` | `env/.env.staging` |
| production | `com.luxenroute.driver` (iOS `com.luxdc.ios`) | `lib/main_production.dart` | `env/.env.production` |

Staging and production share one ID, so one replaces the other on a device; development installs beside them. Staging is the TestFlight test build: never submit it for App Store review.

**Always pass all three flags for the same flavor:**

```
--flavor <flavor>  -t lib/main_<flavor>.dart  --dart-define-from-file=env/.env.<flavor>
```

## 4. Run

Easiest (checks the env file, regenerates env classes, passes the right flags):

```bash
tool/run.sh dev                 # debug on the connected device
tool/run.sh staging release     # release mode
tool/run.sh prod -d <device-id> # extra args go to `flutter run`
```

Or directly with Flutter:

```bash
flutter run --flavor development -t lib/main_development.dart --dart-define-from-file=env/.env.development
flutter run --flavor staging     -t lib/main_staging.dart     --dart-define-from-file=env/.env.staging
flutter run --flavor production  -t lib/main_production.dart  --dart-define-from-file=env/.env.production
```

Add `--release` or `--profile` to run those modes on a device. IDE run configurations for all three flavors are committed:
- Android Studio: `.idea/runConfigurations/` (pick *development*, *staging* or *production*)
- VS Code: `.vscode/launch.json`

Development and staging show a corner banner (**DEV** / **STAGING**, yellow, bottom-right), so testers always know which backend they're on. Production shows no banner.

In debug and profile builds the console shows a **startup report**: each service's status and init time, and the total startup time (tag `Startup`).

## 5. Build

### Quickest: the build script

```bash
tool/build_flavor.sh <dev|staging|prod> <apk|appbundle|ipa> [extra flutter build args]

tool/build_flavor.sh staging apk
tool/build_flavor.sh prod appbundle --build-number 42 --obfuscate --split-debug-info=build/symbols/production
tool/build_flavor.sh staging ipa --export-method ad-hoc
```

The script:
1. checks that `env/.env.<flavor>` exists, has the right `FLAVOR`, and has a real `API_BASE_URL`;
2. regenerates the env classes, so a changed env file is never shipped stale;
3. builds in release mode with all three flavor flags;
4. prints where the output is.

### Manual commands

Set the flavor once, then copy the command you need:

```bash
FLAVOR=staging   # development | staging | production
ARGS=(--flavor "$FLAVOR" -t "lib/main_$FLAVOR.dart" --dart-define-from-file="env/.env.$FLAVOR")   # works in zsh and bash
```

### Android

| What | Command | Output |
|---|---|---|
| APK (install / share) | `flutter build apk --release "${ARGS[@]}"` | `build/app/outputs/flutter-apk/app-$FLAVOR-release.apk` |
| Smaller APKs, one per CPU | `flutter build apk --release --split-per-abi "${ARGS[@]}"` | `build/app/outputs/flutter-apk/app-*-$FLAVOR-release.apk` |
| App Bundle (Play Store) | `flutter build appbundle --release "${ARGS[@]}"` | `build/app/outputs/bundle/${FLAVOR}Release/app-$FLAVOR-release.aab` |
| Debug APK | `flutter build apk --debug "${ARGS[@]}"` | `build/app/outputs/flutter-apk/app-$FLAVOR-debug.apk` |

> ⚠️ **Release signing is not set up yet.** Release builds are currently signed with the **debug key** (`android/app/build.gradle.kts`). They install fine for testing, but **can't be uploaded to Google Play**. Until a release keystore is configured, use them for internal testing only.

### iOS

The shared Xcode schemes are named after the flavors (`development`, `staging`, `production`), so `--flavor` picks the scheme. Each scheme's pre-action writes the env values into `ios/Flutter/DartDefines.xcconfig` (app name etc.).

| What | Command | Output |
|---|---|---|
| IPA for App Store / TestFlight | `flutter build ipa --release "${ARGS[@]}"` | `build/ios/ipa/*.ipa` (+ `build/ios/archive/Runner.xcarchive`) |
| IPA for ad-hoc install | `flutter build ipa --release --export-method ad-hoc "${ARGS[@]}"` | `build/ios/ipa/*.ipa` |
| App without signing (CI check) | `flutter build ios --release --no-codesign "${ARGS[@]}"` | `build/ios/iphoneos/Runner.app` |

Before the first signed build, open `ios/Runner.xcworkspace` in Xcode, go to **Runner → Signing & Capabilities**, and set the **Team** for every configuration (`Debug|Release|Profile-<flavor>`). Each flavor has its own bundle ID, so each needs its own App ID / provisioning profile.

Upload: drag the `.ipa` into **Transporter**, or open the `.xcarchive` in Xcode → Organizer → Distribute App.

### Version and build number

The version comes from `pubspec.yaml` (`version: 1.0.0+1` → name `1.0.0`, build `1`). Override per build without editing the file:

```bash
flutter build appbundle --release --build-name 1.2.0 --build-number 42 "${ARGS[@]}"
```

The build number must increase for every upload to Play Store or App Store. Staging and production upload to the same store app, so they share one sequence: never reuse a number the other has used.

### Store releases: obfuscation (recommended)

```bash
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols/$FLAVOR "${ARGS[@]}"
flutter build ipa       --release --obfuscate --split-debug-info=build/symbols/$FLAVOR "${ARGS[@]}"
```

Keep `build/symbols/<flavor>/` for each released version: it's needed to read crash stack traces (`flutter symbolize`). Symbol files are git-ignored.

### Clean build (when something is stale)

```bash
flutter clean && flutter pub get
dart run build_runner build --delete-conflicting-outputs
```

## 6. Code generation

| When | Command |
|---|---|
| Env file changed, assets or fonts added | `dart run build_runner build --delete-conflicting-outputs` |
| ARB strings changed (also runs on every build) | `flutter gen-l10n` |
| App icon changed | `dart run flutter_launcher_icons`, then `git checkout ios/Runner.xcodeproj/project.pbxproj` (the tool corrupts one Xcode setting) |
| Native splash changed | `dart run flutter_native_splash:create` |
| Widget keys changed (any UI change) | `python3 tool/generate_key_mapping.py` → updates `docs/appium_keys_mapping.md` / `.xlsx` for QA |

Generated files (`lib/generated/`, `lib/config/env/*.g.dart`, `app_localizations*.dart`) are never edited by hand.

## 7. Checks (before every commit / PR)

```bash
flutter analyze   # must report no issues
flutter test      # unit, widget and architecture tests must pass
```

`test/architecture/` enforces the project rules automatically, for example:
- no raw logging, `setState` or built-in icons;
- spacing and durations from tokens;
- taps through `PressableContainer`;
- offline-first blocs;
- class shape;
- widget keys, including an up-to-date QA mapping.

A failing test message says what to change.

## 8. Project layout (short)

```
lib/
├── main_<flavor>.dart     entry points (call bootstrap only)
├── app/                   bootstrap (startup), App (MaterialApp.router)
├── config/env/            flavor + env values (EnvironmentConfig)
├── core/                  shared code: design system, network, services, widgets, motion, widget keys …
├── features/<feature>/    data / domain / presentation (Clean Architecture)
└── injection_container.dart   GetIt setup
```

Full structure: [docs/project/folder-structure.md](docs/project/folder-structure.md) · Architecture and conventions: [docs/architecture/clean-architecture.md](docs/architecture/clean-architecture.md)

## 9. Branches

`feature/YYYY-MM-DD-<name>` or `fix/YYYY-MM-DD-<name>`, branched from `main`. New features start with a plan in `docs/plans/<feature>_plan.md` (template in `docs/templates/`).

## 10. Troubleshooting

| Problem | Fix |
|---|---|
| `StateError: Native flavor "x" was built with the y entry point` | `--flavor`, `-t` and `--dart-define-from-file` point at different flavors. Use the same flavor in all three. |
| `EnvironmentConfig.initialize must run…` / missing `env_<flavor>.g.dart` | Create `env/.env.<flavor>`, then run `build_runner`. |
| iOS app name doesn't match the flavor | Build through the flavor scheme (`--flavor …`) so the pre-action writes `DartDefines.xcconfig`. |
| iOS signing errors | Set the Team for each `*-<flavor>` configuration in Xcode (see §5 iOS). |
| Weird build errors after switching branches | Clean build (§5). |
