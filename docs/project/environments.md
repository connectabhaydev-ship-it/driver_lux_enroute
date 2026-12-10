# Environments and flavors

## Flavors and IDs

| Flavor | Android applicationId / iOS bundle ID | App name (from env) | Entry point | Env file |
|---|---|---|---|---|
| development | `com.luxenroute.driver.dev` | `Lux Enroute Dev` | `lib/main_development.dart` | `env/.env.development` |
| staging | `com.luxenroute.driver.staging` | `Lux Enroute Stg` | `lib/main_staging.dart` | `env/.env.staging` |
| production | `com.luxenroute.driver` | `Lux Enroute` | `lib/main_production.dart` | `env/.env.production` |

Development and staging show a corner **banner** (`DEV` / `STAGING`, yellow, bottom-right; `AppEnvironment.bannerLabel`, `lib/app/flavor_banner.dart`). Production shows none, and Flutter's DEBUG banner is disabled.

Run and build with `tool/run.sh` / `tool/build_flavor.sh` (they check the env file and regenerate env classes first). See README §4–5.

All IDs start with the `com.luxenroute.driver` prefix. The driver app uses `com.luxenroute.driver` with the same suffixes. All three flavors can be installed side by side.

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
| `TERMS_URL` | `EnvironmentConfig.termsUrl` | — | — |
| `PRIVACY_URL` | `EnvironmentConfig.privacyUrl` | — | — |
| `API_BASE_URL` | `EnvironmentConfig.apiBaseUrl` → Dio `baseUrl` (set in `DioApiService`) | — | — |
| `GOOGLE_MAPS_API_KEY_ANDROID` | `EnvironmentConfig.googleMapsApiKey` on Android → `GoogleMapsService` (Geocoding, Places (New), Routes; masked in logs) | `manifestPlaceholders["googleMapsApiKey"]` → `com.google.android.geo.API_KEY` meta-data | — |
| `GOOGLE_MAPS_API_KEY_IOS` | `EnvironmentConfig.googleMapsApiKey` on iOS → `GoogleMapsService` | — | `NATIVE_KEYS` → `GMSApiKey = $(GOOGLE_MAPS_API_KEY_IOS)` in Info.plist → `GMSServices.provideAPIKey` in `AppDelegate` |
| `STRIPE_PUBLISHABLE_KEY` | `EnvironmentConfig.stripePublishableKey` → `StripeCardTokenService` (set on first card add, not at startup) | — | — |
| `MQTT_HOST`, `MQTT_PORT` (default 1883), `MQTT_USE_TLS` | `EnvironmentConfig.mqttHost` / `mqttPort` / `mqttUseTls` → `RealtimeConfig` → `MqttRealtimeService` (chat). Empty host = realtime off | — | — |
| `MQTT_USERNAME`, `MQTT_PASSWORD` | The broker login shared by every client (from the backend team); never logged | — | — |
| `MQTT_TOPIC_ENV` | The server's `environment` (`dev` …): topics are `lux/{env}/…`. Empty = realtime off | — | — |
| `APP_STORE_ID` | `EnvironmentConfig.appStoreId` → `AppUpdateGate`: iOS "Update Now" opens `apps.apple.com/app/id<ID>` (Android uses the package name). Empty = no iOS link | — | — |
| `DEBUG_EMAIL`, `DEBUG_PASSWORD` | `EnvironmentConfig.debugEmail` / `debugPassword`: test login prefilled on Login; debug builds only, empty in production | — | — |

## Android

`android/app/build.gradle.kts`:
- `appFlavors` maps flavor → `applicationIdSuffix` (`.dev`, `.staging`, none).
- `readEnvFile(flavor)` parses `../env/.env.<flavor>`; dart-defines override it when their `FLAVOR` matches.
- `resValue("string", "app_name", …)`. `AndroidManifest.xml` uses `android:label="@string/app_name"`.
- `manifestPlaceholders["googleMapsApiKey"]` from `GOOGLE_MAPS_API_KEY_ANDROID` (Maps SDK meta-data in `AndroidManifest.xml`).
- Namespace and `MainActivity` package: `com.luxenroute.driver`.
- Firebase: one `google-services.json` per flavor in `android/app/src/<flavor>/` (read by the Google services Gradle plugin). Only `development` has one so far; staging / production builds fail until theirs is added.

## iOS

- Build configurations: `Debug|Release|Profile-<flavor>` (9), plus the original `Debug/Release/Profile`. Created with the `xcodeproj` gem.
- One xcconfig per configuration in `ios/Flutter/` (e.g. `Debug-staging.xcconfig`):
  ```
  #include "Generated.xcconfig"
  APP_NAME = Lux Enroute          // fallback
  #include? "DartDefines.xcconfig"
  ```
- `PRODUCT_BUNDLE_IDENTIFIER` is set per configuration (Runner + `RunnerTests`).
- Shared schemes `development`, `staging`, `production` (`ios/Runner.xcodeproj/xcshareddata/xcschemes/`). Each has a Build pre-action that runs `ios/scripts/write_dart_defines_xcconfig.sh` (Provide build settings from: Runner).
- No CocoaPods: plugins build through Swift Package Manager; there is no Podfile and no Pods include in the xcconfigs. If a plugin ever forces CocoaPods back, add the Pods includes and the nine `'<Mode>-<flavor>' => :debug/:release` entries to the generated Podfile's `project 'Runner', {…}` block.
- Firebase: one `GoogleService-Info.plist` per flavor in `ios/config/<flavor>/`, copied into the app by the Runner build phase "Copy GoogleService-Info.plist" (`ios/scripts/copy_google_service_info.sh`, flavor from `${CONFIGURATION#*-}`). A missing file is a build warning and push stays off. Only `development` has one so far. Push also needs the Push Notifications capability (Xcode → Signing & Capabilities) and an APNs key in the Firebase project.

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
