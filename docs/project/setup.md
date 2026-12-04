# Setup

## Toolchain

| Tool | Version |
|---|---|
| Flutter | 3.47.5 (stable) |
| Dart | 3.13.4 |
| Android Gradle Plugin | 9.2.1 |
| Gradle | 9.8.1 |
| Kotlin | 2.4.0 |
| Android compileSdk / targetSdk | 37 / 37 |
| iOS plugin integration | Swift Package Manager (Flutter default; no Podfile) |

## First run

```bash
cp env/.env.example env/.env.development   # also .env.staging, .env.production
# fill in the real values; FLAVOR must match the file name
flutter pub get
dart run build_runner build --delete-conflicting-outputs   # envied + flutter_gen
flutter run --flavor development -t lib/main_development.dart --dart-define-from-file=env/.env.development
```

Firebase (push notifications) config per flavor: `android/app/src/<flavor>/google-services.json` and `ios/config/<flavor>/GoogleService-Info.plist` (see `environments.md`). Without them the app runs with push off.

Run configurations for all three flavors are committed:
- Android Studio: `.idea/runConfigurations/{development,staging,production}.xml`
- VS Code: `.vscode/launch.json`

## Everyday commands

Scripts (preferred): `tool/run.sh <dev|staging|prod> [mode] [args]` and `tool/build_flavor.sh <dev|staging|prod> <apk|appbundle|ipa> [args]`. Full guide: the root `README.md`.

```bash
# Run (always pass the three flags with the same flavor)
flutter run --flavor <flavor> -t lib/main_<flavor>.dart --dart-define-from-file=env/.env.<flavor>

# Build
flutter build apk       --flavor production -t lib/main_production.dart --dart-define-from-file=env/.env.production
flutter build appbundle --flavor production -t lib/main_production.dart --dart-define-from-file=env/.env.production
flutter build ipa       --flavor production -t lib/main_production.dart --dart-define-from-file=env/.env.production

# Codegen — after changing env files or assets
dart run build_runner build --delete-conflicting-outputs

# Localization — after changing ARB files (also runs on build)
flutter gen-l10n

# Checks
flutter analyze
flutter test
```

`<flavor>` is one of `development`, `staging`, `production`.
