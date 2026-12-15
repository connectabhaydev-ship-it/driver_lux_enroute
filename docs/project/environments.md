# Environments and flavors

## Flavors and IDs

| Flavor | Android applicationId / iOS bundle ID | App name (from env) | Entry point | Env file |
|---|---|---|---|---|
| development | `com.luxenroute.driver.dev` | `Lux Enroute Dev` | `lib/main_development.dart` | `env/.env.development` |
| staging | Same as production (one store app) | `Lux Enroute Driver Stg` | `lib/main_staging.dart` | `env/.env.staging` |
| production | Android `com.luxenroute.driver` / iOS `com.luxdc.ios` | `Lux Enroute` | `lib/main_production.dart` | `env/.env.production` |

Development and staging show a corner **banner** (`DEV` / `STAGING`, yellow, bottom-right; `AppEnvironment.bannerLabel`, `lib/app/flavor_banner.dart`). Production shows none, and Flutter's DEBUG banner is disabled.

Run and build with `tool/run.sh` / `tool/build_flavor.sh` (they check the env file and regenerate env classes first). See README §4–5.

All IDs start with the `com.luxenroute.driver` prefix, except the staging and production iOS bundle ID `com.luxdc.ios` (the existing App Store Connect app, Apple ID 6454786994, SKU LuxEnrouteDriver).

**Staging shares the production IDs**: it is the test build for TestFlight, on the dev server for now. Installing one replaces the other (development installs beside them), and every upload of either needs a build number not used before. Never submit a staging build for App Store review.

## How values flow

```
env/.env.<flavor>
 ├─ envied (build_runner) ──▶ lib/config/env/env_<flavor>.g.dart ──▶ EnvironmentConfig.instance (Dart)
 ├─ android/app/build.gradle.kts reads the file ──▶ resValue / manifestPlaceholders (Android)
 └─ ios/scripts/write_dart_defines_xcconfig.sh (scheme pre-action) ──▶ ios/Flutter/DartDefines.xcconfig ──▶ Info.plist $(KEY)
```

- Only `env/.env.example` is committed. `env/.env.*`, `*.g.dart` under `lib/config/env/` and `ios/Flutter/DartDefines.xcconfig` are git-ignored.
- Dart reads values only through `EnvironmentConfig.instance` (`lib/config/env/environment_config.dart`).
- `bootstrap()` throws at startup if the native flavor and the Dart entry point don't match.

## Current keys

| Key | Dart | Android | iOS |
|---|---|---|---|
| `FLAVOR` | — (checks) | dart-define match | dart-define match |
| `APP_NAME` | `EnvironmentConfig.appName` | `@string/app_name` (resValue) | `CFBundleDisplayName = $(APP_NAME)` |
| `API_BASE_URL` | `EnvironmentConfig.apiBaseUrl` → Dio `baseUrl` (set in `DioApiService`) | — | — |
| `GOOGLE_MAPS_API_KEY_ANDROID` | `EnvironmentConfig.googleMapsApiKey` on Android → `GoogleMapsService` (Geocoding, Places (New), Routes; masked in logs) | `manifestPlaceholders["googleMapsApiKey"]` → `com.google.android.geo.API_KEY` meta-data | — |
| `GOOGLE_MAPS_API_KEY_IOS` | `EnvironmentConfig.googleMapsApiKey` on iOS → `GoogleMapsService` | — | `NATIVE_KEYS` → `GMSApiKey = $(GOOGLE_MAPS_API_KEY_IOS)` in Info.plist → `GMSServices.provideAPIKey` in `AppDelegate` |
| `MQTT_HOST`, `MQTT_PORT` (default 1883), `MQTT_USE_TLS` | `EnvironmentConfig.mqttHost` / `mqttPort` / `mqttUseTls` → `RealtimeConfig` → `MqttRealtimeService` (chat). Empty host = realtime off | — | — |
| `MQTT_USERNAME`, `MQTT_PASSWORD` | The broker login shared by every client (from the backend team); never logged | — | — |
| `MQTT_TOPIC_ENV` | The server's `environment` (`dev` …): topics are `lux/{env}/…`. Empty = realtime off | — | — |
| `APP_STORE_ID` | `EnvironmentConfig.appStoreId` → `AppUpdateGate`: iOS "Update Now" opens `apps.apple.com/app/id<ID>` (Android uses the package name). Empty = no iOS link | — | — |

## Android

`android/app/build.gradle.kts`:
- `appFlavors` maps flavor → `applicationIdSuffix` (`.dev` for development, none for staging and production).
- `readEnvFile(flavor)` parses `../env/.env.<flavor>`; dart-defines override it when their `FLAVOR` matches.
- `resValue("string", "app_name", …)`. `AndroidManifest.xml` uses `android:label="@string/app_name"`.
- `manifestPlaceholders["googleMapsApiKey"]` from `GOOGLE_MAPS_API_KEY_ANDROID` (Maps SDK meta-data in `AndroidManifest.xml`).
- Namespace and `MainActivity` package: `com.luxenroute.driver`.
- Firebase: one `google-services.json` per flavor in `android/app/src/<flavor>/` (read by the Google services Gradle plugin). All are in one Firebase project (`lux-enroute-d4397`); staging holds a copy of the production file (same ID): replace both together.

## iOS

- Build configurations: `Debug|Release|Profile-<flavor>` (9), plus the original `Debug/Release/Profile`. Created with the `xcodeproj` gem.
- One xcconfig per configuration in `ios/Flutter/` (e.g. `Debug-staging.xcconfig`):
  ```
  #include "Generated.xcconfig"
  FLUTTER_TARGET = lib/main_staging.dart
  APP_NAME = Lux Enroute          // fallback
  #include? "DartDefines.xcconfig"
  ```
- `FLUTTER_TARGET` is pinned per flavor, so Product → Archive in Xcode builds the right entry point whatever Flutter last wrote to `Generated.xcconfig`. Xcode doesn't regenerate the env classes: after editing an env file, run `build_runner` (or use `tool/build_flavor.sh`) first.
- `PRODUCT_BUNDLE_IDENTIFIER` is set per configuration (Runner + `RunnerTests`).
- Shared schemes `development`, `staging`, `production` (`ios/Runner.xcodeproj/xcshareddata/xcschemes/`). Each has a Build pre-action that runs `ios/scripts/write_dart_defines_xcconfig.sh` (Provide build settings from: Runner).
- No CocoaPods: plugins build through Swift Package Manager; there is no Podfile and no Pods include in the xcconfigs. If a plugin ever forces CocoaPods back, add the Pods includes and the nine `'<Mode>-<flavor>' => :debug/:release` entries to the generated Podfile's `project 'Runner', {…}` block.
- Firebase: one `GoogleService-Info.plist` per flavor in `ios/config/<flavor>/`, copied into the app by the Runner build phase "Copy GoogleService-Info.plist" (`ios/scripts/copy_google_service_info.sh`, flavor from `${CONFIGURATION#*-}`). A missing file is a build warning and push stays off. Staging holds a copy of the production file (same ID): replace both together. The Push Notifications capability is on for every flavor (`aps-environment` in `ios/Runner/Runner.entitlements`; `development` there, Xcode switches it to `production` when exporting for TestFlight / App Store). Push also needs an APNs key uploaded for the driver iOS app in the Firebase console.

## Adding a new env key (checklist)

1. Add it to `env/.env.example` (placeholder) and every `env/.env.<flavor>`.
2. `EnvKeys` + a getter on `EnvValues`.
3. `@EnviedField` + override in `EnvDevelopment`, `EnvStaging`, `EnvProduction`.
4. A getter on `EnvironmentConfig`.
5. Native only: read it in `build.gradle.kts` (`resValue` / `manifestPlaceholders`) and add it to `NATIVE_KEYS` in the iOS script (and a fallback in the xcconfigs if needed).
6. `dart run build_runner build --delete-conflicting-outputs`.
7. Update the **Current keys** table above.

## Adding a new flavor

Add it to `AppEnvironment`, add a `main_<flavor>.dart`, `env_<flavor>.dart` and `env/.env.<flavor>`, add it to `appFlavors` in Gradle, then create the three iOS configs, xcconfigs and scheme. Update this doc.
