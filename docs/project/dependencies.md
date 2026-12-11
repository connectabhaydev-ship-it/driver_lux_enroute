# Dependencies

Policy: use the **latest** versions. Add packages with `flutter pub add <pkg>` (it picks the newest compatible version), then check `flutter pub outdated --no-transitive`. Record anything held back below.

## Runtime

| Concern | Package | Version |
|---|---|---|
| State | `bloc`, `flutter_bloc`, `hydrated_bloc`, `equatable` | 9.2.2, 9.1.2, 11.0.1, 3.0.0 |
| DI | `get_it` | 9.3.0 |
| Networking | `dio` | 5.11.1 |
| Functional errors | `dartz` | 0.10.1 |
| Routing | `go_router` | 18.1.5 |
| Env | `envied` | 1.3.10 |
| Localization | `flutter_localizations` (sdk), `intl` | —, 0.20.3 |
| Storage | `hive_ce` (local box; also used by `hydrated_bloc`), `flutter_secure_storage` (tokens), `path_provider` | 2.24.0, 11.2.0, 2.1.6 |
| Connectivity | `connectivity_plus` | 7.3.2 |
| Realtime (MQTT) | `mqtt_client` | 10.14.0 |
| Permissions | `permission_handler` | 13.0.2 (needs compileSdk ≥ 37) |
| App info | `package_info_plus` (app version sent to the API) | 10.2.2 |
| Maps | `google_maps_flutter` | 2.20.0 (only in `AppMap`, `core/widgets/maps/`; keys: `GOOGLE_MAPS_API_KEY_ANDROID` / `_IOS`) |
| Location | `location` | 10.2.0 (only in `DeviceLocationService`; background mode via its foreground service (`FOREGROUND_SERVICE_LOCATION`, type `location`), iOS `location` background mode, "while in use" permission only) |
| Alerts | `toastification` | 3.2.2 |
| Loading UI | `skeletonizer`, `lottie` | 3.0.0, 3.8.2 |
| SVG | `flutter_svg` | 2.5.1 |
| Network image disk cache | `cached_network_image` (brings `flutter_cache_manager`, `sqflite`) | 4.1.1 |
| Card network detection | `credit_card_type_detector` (pure Dart; imported only in `core/utils/card_utils.dart`) | 3.0.0 |
| Neumorphic shadow | `flutter_neumorphism_ui` | 1.0.2 (only in `AppCircleButton`; shadows only — taps stay on `PressableContainer`) |
| Card tokenization | `flutter_stripe` | 15.0.0 (only in `core/services/card_token_service/stripe_card_token_service.dart`; Android: `FlutterFragmentActivity`, AppCompat themes, `proguard-rules.pro`; iOS ≥ 13) |
| Push notifications | `firebase_core`, `firebase_messaging`, `flutter_local_notifications` | 5.2.0, 17.1.0, 23.0.4 (only in `core/services/notification_service/` + `bootstrap.dart`; Android: Google services Gradle plugin 4.4.4, core library desugaring `desugar_jdk_libs` 2.1.5, `POST_NOTIFICATIONS`; iOS: `remote-notification` background mode) |
| App icon badge | `app_badge_plus` | 1.4.0 (only in `core/services/app_badge_service/`; launcher permissions come from the plugin's manifest) |
| Logging | `logger` | 2.8.0 |
| External links | `url_launcher` | 6.3.3 (only through `UrlLauncherUtils.open`; no native setup since `canLaunchUrl` isn't used) |
| In-app web pages | `webview_flutter` | 4.14.1 (only in `core/widgets/web_view/`; no native setup: no cleartext / ATS exceptions) |
| Annotations | `meta` | 1.19.0 (`@immutable` in pure-Dart files and the domain layer, which must not import Flutter) |

## Dev

| Package | Version | Note |
|---|---|---|
| `envied_generator` | 1.3.10 | |
| `build_runner` | 2.16.2 | Latest is 2.17.x; held back by the generators' constraints |
| `flutter_gen_runner` | 5.15.0 | Output `lib/generated/assets.gen.dart` |
| `flutter_launcher_icons` | 0.14.4 | `flutter_launcher_icons.yaml`. ⚠️ After running it, revert its `project.pbxproj` change (see decisions) |
| `flutter_native_splash` | 2.4.8 | `flutter_native_splash.yaml` |
| `flutter_lints` | 6.0.0 | |

## Pending (add when needed)

`file_picker`.

## Not used, by decision

| Package | Why not |
|---|---|
| `shared_preferences` | Replaced by Hive (`hive_ce`), which is faster, synchronous after open, and already in the app via `hydrated_bloc` |
| `hive_ce_flutter` | `Hive.init(path)` with the existing `path_provider` is enough |
| `animations`, `flutter_animate` | Flutter's built-in animation APIs + `core/motion` cover our needs; keeps the app light |
| `cached_network_image`, `flutter_cache_manager` | Extra weight (pulls in `sqflite`); network images use Flutter's in-memory cache |
| Any local database (`sqflite`, `drift`, `isar` …) | Offline-first uses the HydratedBloc cache instead |

