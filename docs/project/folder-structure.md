# Folder structure

Source templates: `PROJECT_STRUCTURE.md` (Clean Architecture + BLoC) and `env_flavor_setup_guide.md` (flavors). Where they conflict, the **flavor guide wins** on env/config: `envied` + `env/` + `main_<flavor>.dart` replaces `flutter_dotenv` + root `.env.*` + `main.dart`.

`core/` is partly implemented — see the ✅ markers in [`lib/core/`](#libcore). The rest are stubs filled in manually.

## Root

```
driver_lux_enroute/
├── android/                 # Flavors in app/build.gradle.kts (see environments.md)
│   └── app/src/{development,staging,production}/  # google-services.json per flavor
├── ios/
│   ├── config/{development,staging,production}/   # GoogleService-Info.plist per flavor
│   ├── Flutter/             # {Debug,Release,Profile}-{flavor}.xcconfig
│   └── scripts/             # write_dart_defines_xcconfig.sh (scheme pre-action), copy_google_service_info.sh (build phase)
├── assets/
│   ├── fonts/               # one subfolder per family: poppins/ (400/500/600/700 + OFL.txt)
│   ├── ic_launcher/          # launcher_icon.png — provided
│   ├── splash/               # android12_logo.png (padded launcher icon for Android 12+ splash; not bundled)
│   ├── images/               # app_logo (Lux Enroute logo: auth screens, loading overlay), pickup_marker, drop_off_marker, location_marker, no_history, lux_logo (bottom nav) — provided
│   └── svgs/                 # provided icons → Assets.svgs.<name>.svg()
├── docs/                    # Knowledge base (this folder); appium_keys_mapping.md/.xlsx are generated; api/ = backend Postman collection
├── tool/                    # run.sh, build_flavor.sh (+ flavor_common.sh), generate_key_mapping.py — scripts ported from the Zippiee driver app
├── env/
│   ├── .env.example         # committed
│   └── .env.{development,staging,production}   # git-ignored
├── lib/
├── test/                    # mirrors lib/ (test/core/network/…, test/config/…)
│   ├── architecture/        # rule checks over lib/: disposables (focus nodes/controllers), no raw logging, no setState, no built-in icons, no raw spacing/durations, offline-first blocs, class shape (abstract final / DI singletons / @immutable), taps via PressableContainer (helper: support/source_rules.dart)
│   └── support/             # FakeEnvValues, FakeAuthService, FakeHttpAdapter, RecordingLogger, InMemoryHydratedStorage
├── .idea/runConfigurations/ # Android Studio run configs per flavor (committed)
├── .vscode/launch.json      # VS Code run configs per flavor
├── docs/project/rules.md                # Working rules
├── analysis_options.yaml    # flutter_lints + strict typing + extra lints (clean-architecture.md)
├── flutter_launcher_icons.yaml  # app icon config (all flavors)
├── flutter_native_splash.yaml   # native splash config
├── l10n.yaml
└── pubspec.yaml             # flutter_gen config lives here
```

## `lib/`

```
lib/
├── main_development.dart     # bootstrap(AppEnvironment.development, EnvDevelopment())
├── main_staging.dart
├── main_production.dart
├── app/
│   ├── app_keys.dart         # single import for all Appium widget keys (CommonWidgetKeys + every <Feature>WidgetKeys)
│   ├── bootstrap.dart        # flavor check, EnvironmentConfig, BlocObserver, storage, DI + startup status log, runApp
│   ├── flavor_banner.dart    # DEV / STAGING corner banner (none in production)
│   ├── text_settings_lock.dart # ignores the phone's font size and bold text settings
│   └── app.dart              # MaterialApp.router (themes, l10n, router)
├── config/env/               # AppEnvironment, EnvKeys, EnvValues, Env<Flavor>, EnvironmentConfig, env.dart barrel
├── injection_container.dart  # getIt + ServiceLocator.setup() + service shortcuts
├── generated/
│   └── assets.gen.dart       # flutter_gen output — DO NOT EDIT
├── core/
└── features/
```

## `lib/core/`

✅ = implemented (generic code ported from the `pcs` reference, 2026-12-01). Everything else is a **stub** (empty class + one-line purpose comment), filled in manually — keep the file and class names.

```
core/
├── constants/          constants.dart (barrel)
│   ├── app_constants     ✅ pagination defaults, scroll offset, OTP length
│   ├── tracking_constants ✅ live tracking thresholds (on-route 50 m, match-ahead 300 m, 5 m jitter, 500 m snap, 3 route retries 60 s apart; no rerouting, unlike the customer app)
│   ├── common_keys       ✅ Appium keys for shared widgets (`common_…`; see widget-keys.md)
│   └── app_strings, key_constants          stubs
├── design_system/      design_system.dart (barrel)
│   ├── tokens/         ✅ app_spacing, app_radius, app_elevation, app_sizes, app_motion, app_opacity,
│   │                      app_breakpoints (Material 3 values — see clean-architecture.md § Design tokens)
│   │                   ✅ app_colors, app_fonts, app_text_styles (from the design stylesheet)
│   └── theme/          ✅ app_light_theme; app_dark_theme = null until a dark palette is designed
│       └── component_themes/   ✅ one class per component, `light(ColorScheme)`: custom_app_bar_theme,
│                               custom_button_theme (filled/elevated/outlined/text), custom_card_theme,
│                               custom_bottom_sheet_theme, custom_input_decoration_theme, custom_dialog_theme,
│                               custom_switch_theme, custom_tab_bar_theme
├── enums/              ✅ app enums (TripStatus, TripHistoryTab, OtpPurpose, OtpChannel), one per file with its UI extension + enums.dart barrel
├── extensions/         ✅ context_ (theme, l10n, media query), map_ (removeNullOrEmpty),
│                          widget_ (skeletonize, pull-to-refresh, withPadding(EdgeInsets)) + extensions.dart barrel
├── global/             global.dart barrel
│   ├── cubits/         ✅ theme_cubit, locale_cubit (HydratedCubit, provided in app.dart)
│   ├── states/         ✅ locale_state
│   ├── models/         ✅ pagination_model
│   └── observer/       ✅ bloc_observer (AppBlocObserver)
├── localization/       localization.dart barrel
│   ├── app_locale.dart ✅ SupportedLanguage enum + AppLocale.supportedLocales
│   ├── app_l10n.dart   ✅ `appL10n` — strings without a BuildContext (validators, network, services)
│   └── l10n/           app_en.arb (+ generated app_localizations*.dart)
├── mixins/             ✅ infinite_scroll_mixin + mixins.dart barrel
├── motion/             ✅ EntranceAnimation, AppAnimatedSwitcher, SkeletonSwitcher + motion.dart barrel (Flutter built-ins only)
├── network/            ✅ network.dart barrel
│   ├── api_response/   ApiStatus (+ isLoading/isSuccess…) + ApiResponse<T>
│   ├── app_exception/  AppExceptions + one subclass per failure (BadRequest, UnAuthorized, NotFound …)
│   ├── constants/      api_endpoints (endpoint paths, relative to env base URL), network_constants (timeouts, content types, auth header)
│   ├── dio/            ApiService (abstract) + DioApiService (HTTP calls + error mapping; takes interceptors)
│   ├── interceptors/   one class per concern + interceptors.dart barrel:
│   │                     connectivity_, auth_token_, unauthorized_ (refresh + retry / sign-out), logging_
│   └── utils/          api_error_parser (server error body → message)
├── services/           services.dart barrel (everything except router.dart — see clean-architecture.md)
│   ├── alert_service/  ✅ BaseAlertService + ToastAlertService (+ alert_service.dart barrel)
│   ├── app_info_service/ ✅ BaseAppInfoService + PackageInfoAppInfoService (`package_info_plus`): app version
│   ├── logger_service/ ✅ AppLogger (static facade — the only way to log), BaseLoggerService,
│   │                      ConsoleLoggerService (package:logger, silent in release) + logger_service.dart barrel
│   ├── auth_service/   ✅ BaseAuthService contract only — AuthService lives in `features/auth/data/services/`
│   ├── file_upload_service/ ✅ BaseFileUploadService.uploadImage → URL + S3FileUploadService (`/api/s3upload/image-upload`)
│   ├── dialog_service/ ✅ BaseDialogService.confirm + AppDialogService (shows AppDialog) + dialog_service.dart barrel
│   ├── navigation_service/
│   │   ├── navigation_service.dart   ✅ BaseNavigationService + global navigatorKey
│   │   ├── common_routes.dart        ✅ CommonRoutes: shared screens opened signed in or out (web page, image viewer)
│   │   └── router.dart               ✅ GoRouter + appRoute() helper (route args live in each feature's `presentation/args/`; tab shell is `features/dashboard`)
│   ├── app_badge_service/ ✅ BaseAppBadgeService + AppBadgePlusService (launcher icon count = server unread count; cleared on logout) + app_badge_service.dart barrel
│   ├── notification_service/ ✅ BaseNotificationService + FcmNotificationService (FCM) + LocalNotificationService (channels, display, background handler) · model/PushNotificationModel · navigator/ (NotificationNavigator, notification_route.dart: tap → screen per `PushNotificationType`) · `pushes` stream (foreground and tapped pushes, read by `RideUpdatesRepository` and chat) + notification_service.dart barrel
│   ├── storage_service/ ✅ BaseStorageService + HiveStorageService (Hive local, secure storage, screen-cache clearing) + storage_service.dart barrel
│   ├── location_service/ ✅ BaseLocationService + DeviceLocationService (`location` pkg) + GeoPoint, LocationFix, LocationFixFilter (which own fixes move the car: valid, ≤ 50 m accuracy, newer, ≥ 5 m, heading)
│   ├── realtime_service/ ✅ BaseRealtimeService + MqttRealtimeService (the only `mqtt_client` import: backoff reconnect, re-subscribe) + RealtimeConfig, RealtimeTopics (`lux/{env}/…`), RealtimeMessage, RealtimeConnectionManager (session / lifecycle / network and network switch → connect, foreground status), DriverLocationPublisher (driver's location every 4 s, retained, REST fallback, cleared on sign-out) + realtime_service.dart barrel
│   ├── maps_service/   ✅ BaseMapsService + GoogleMapsService (Geocoding, Places (New), Routes over its own ApiService) + PlaceAddress, PlaceSuggestion, RouteProgress (forward-only route matching, shrinking line); `models/` request models (ComputeRoute, PlaceAutocomplete)
│   ├── internet_service ✅, permission_service ✅
│   ├── driver_permission_service/ ✅ BaseDriverPermissionService + AppDriverPermissionService (location + notifications: asked on the dashboard, required for Enroute / Start Ride)
│   └── file_picker_service   stub (needs file_picker package)
├── utils/              utils.dart barrel
│   ├── date_time_utils, enum_utils, ui_utils   ✅
│   ├── geo_utils                                          ✅ GeoUtils (haversine distance, bearing, lerp, short-way turn, nearest point on a segment)
│   └── url_launcher_utils                                 ✅ UrlLauncherUtils.open (external links)
├── validators/         ✅ app_validators (localized), vehicle_validators (per-country vehicle rules, picked by dial code; one subclass per country, e.g. us_vehicle_validators) + validators.dart barrel
├── widget_keys/        ✅ ALL Appium widget keys, one file per feature (see widget-keys.md)
│   ├── widget_keys.dart          barrel — the one import
│   ├── common_widget_keys.dart   CommonWidgetKeys (shared widgets, `common_…`)
│   └── <feature>_widget_keys.dart   <Feature>WidgetKeys (`<feature>_…`), e.g. splash_widget_keys.dart
└── widgets/            widgets.dart barrel
    ├── common_divider, universal_image   ✅ (theme-driven)
    ├── page_not_found_screen   ✅ PageNotFoundScreen: router fallback for an unknown location
    ├── web_view/      ✅ AppWebViewScreen + WebPageArgs + WebPageError (`/web-page`) + web_view.dart barrel
    ├── image_viewer/  ✅ ImageViewerScreen + ImageViewerArgs (full-screen zoomable photo, `/image-viewer`) + image_viewer.dart barrel
    ├── pressable_container   ✅ the only tap wrapper for custom items (press scale, feedback, semantics)
    ├── buttons/app_circle_button   ✅ AppCircleButton: round icon button (.close() / .back() + keys)
    ├── checkboxes/   ✅ AppCheckbox (rounded square, inner fill, optional label) + checkboxes.dart barrel
    ├── dialogs/   ✅ AppDialog: confirmation dialog (tone, ringed badge) + dialogs.dart barrel
    ├── buttons/app_button   ✅ AppButton: primary / destructive / secondary (+ icon, loading, disabled)
    ├── app_loading_indicator   ✅ the only spinner (small/medium/large, .page())
    ├── otp_fields/    ✅ OtpField (6 boxes, built-in TextField, SMS autofill) + otp_fields.dart barrel
    ├── text_fields/   ✅ CustomFormField, FieldTitle, EmailField, PasswordField, PhoneField, AppSelectField, OutsideTapUnfocus + text_fields.dart barrel
    ├── tiles/         ✅ AppTile (pill / card; leading, title, subtitle, trailing) + tiles.dart barrel
    └── app_bars/ bottom_nav_bar/ bottom_sheets/ checkboxes/ dialogs/ dropdowns/
        otp_fields/ pull_to_refresh/ radio_buttons/   empty — styled widgets come with the design system
```

**Barrels:** every `core/` subfolder exposes one `<folder>.dart` exporting its files. When you add a file, add it to the barrel.

## `lib/features/<feature>/`

```
features/<feature>/
├── inject_<feature>.dart
├── data/
│   ├── data_sources/{local,remote}/<feature>_{local,remote}_data_source.dart
│   ├── models/<thing>_model.dart, models/request/<thing>_request_model.dart
│   └── repositories/<feature>_repository_impl.dart
├── domain/
│   ├── entities/<thing>_entity.dart, <thing>_param.dart
│   ├── repositories/<feature>_repository.dart
│   └── use_cases/<feature>_use_case.dart
└── presentation/
    ├── bloc/<flow>/<flow>_{bloc,event,state}.dart
    ├── screens/
    └── widgets/
```

Current features:
- `app_update`: launch version check, identical in both apps; `AppUpdateCubit` (cache off) → `AppUpdateUseCase` (version from `BaseAppInfoService`, `appType` from `AppConstants.appRole` × platform via `core/enums/AppVersionPlatform`: `androidD` / `iosD` here) → `GET /api/version/check`; `presentation/widgets/AppUpdateGate` (in `App`'s builder) shows `UpdateAvailableDialog` once the app leaves the splash, optional or forced (`AppUpdateType`), and opens the store (`StoreEndpoints`); `inject_app_update.dart`.
- `splash`: launch screen (`/splash`). Signed out → Welcome; signed in → `/history` (`signedInHome`).
- `dashboard`: signed-in shell (`DashboardRoutes`, `StatefulShellRoute.indexedStack`) with the floating `AppBottomNavBar` (LUX logo first, not a tab; it pushes Ongoing Rides); `widgets/OnTripCards` (floating card / carousel of the rides under way); the shell holds `UpcomingRidesCubit`, `StaleHistoryCubit` and `StaleEarningsCubit`; tabs `earnings` (`/earnings`, Driver Payments weekly summary + latest week, see [earnings_plan.md](../plans/earnings_plan.md)), `history` (`/history`, see below), `settings` (`/settings`).
- `rides`: `OngoingRidesScreen` (`/history/ongoing`, `time=present`, see [ongoing_rides_plan.md](../plans/ongoing_rides_plan.md)); `UpcomingRidesList` (History's Upcoming tab, `GET /api/booking?time=future`, see [rides_plan.md](../plans/rides_plan.md)): shared `Ride` / `RideModel` (also used by earnings) with `RideRider`, `RideDriver`, `FareDetails`, `CancellationBreakdown`; `RidesRemoteDataSource`, `RidesRepository(Impl)`, `RidesUseCase`; `RideListCubit` (abstract, paged + cached) + `RideListView` (list body: skeleton, paging, empty, pull to refresh), `UpcomingRidesCubit`, `RideAssignmentCubit` (accept / reject / cancel) + `RideAssignmentListener`, `confirmCancelRide` / `confirmRejectRide`, `CancelRideLink` (red link with spinner: Ride Details, Active Ride); `UpcomingRideCard` ("View ride details ›"), `RideRequestCard` (Accept + `DeclineRideLink`), `RideOfferGate` + `RideOfferCubit` + `RideOfferDialog` (a new offer over any screen, once each; Accept + `DeclineRideLink`), `RideRequestScreen` (`/history/request`) on the shared `RideSummaryCard` (`core/widgets/route`); `RideDetailsScreen` (`/history/details`, `RidesRoutes`, `RideArgs` as `extra`; Ride Request is replaced by it after accept / reject) with `RideRouteScope` + `RideRouteMap` + `RideRouteCubit` (cached per ride; its pickup → drop-off route also fills a missing time or distance), `RideFareBreakdown`; `ActiveRideScreen` (`/history/active`, map + sheet, see [active_ride_plan.md](../plans/active_ride_plan.md)) with `RideProgressCubit` (status steps), `RideTrackingCubit` (driver position + trip GPS trail, cached per ride), `RideRiderHeader`, shared `rideMarkers`; `ActiveRideResumer` (in the dashboard shell) and `OpenUpcomingRideX` (open a ride of the list); `RateRiderScreen` (`/history/rate`) + `RateRiderCubit`. `inject_rides.dart`.
- `chat`: Chat with one person (`/chat`, `ChatRoutes`, `ChatArgs` as `extra`; opened from Active Ride), see [chat_plan.md](../plans/chat_plan.md). Same code in both apps; only `ChatConfig` in `inject_chat.dart` differs. History over REST (`ChatRemoteDataSource`), live messages / receipts / presence over `BaseRealtimeService` (`ChatRealtimeDataSource`); `ChatRepository(Impl)`, `ChatUseCase`; `ChatCubit` (cached per person, text + images); `ChatScreen`, `ChatBubble`, `ChatComposer`; Messages inbox (`/chats`): `ConversationsCubit` (paged, search, delete), `ConversationsScreen`, `ConversationTile`; `UnreadChatsCubit` + `ChatUnreadBadge` (Settings "Messages" row); `PeerUnreadCubit` + `PeerChatButton` (chat button with the rider's unread badge: Active Ride, Ride Details). `inject_chat.dart`.
- `history`: History tab, Upcoming / Completed / Cancelled, chosen by the URL (`/history?tab=`) (`TripHistoryTab` → `time` / `status` of `GET /api/booking`, see [history_plan.md](../plans/history_plan.md)): `HistoryRidesCubit` (a `RideListCubit` for Completed and Cancelled, cached by tab), `StaleHistoryCubit` (tabs due a reload after a ride ended), `HistoryRideCard`; tabs kept alive in an `IndexedStack`, each fetched on first open. Uses the `rides` data layer. `inject_history.dart`.
- `settings`: Settings tab (`SettingsHeader`, `SettingsMenuTile`); `SettingsCubit` reads the stored driver, `DeleteAccountCubit` (`PUT /api/driver/delete/my/account`); Logout uses `LogoutCubit` from `auth`. `DriverDetailsScreen` (view + edit mode, `/settings/driver-details[/edit]`, `SettingsRoutes`); photos use the shared circular `AppAvatar`. Driver profile update (`PUT /api/driver`): `data` (`ProfileRemoteDataSource`, `ProfileRepositoryImpl`, `UpdateProfileRequestModel`), `domain` (`ProfileRepository`, `ProfileUseCase`, `UpdateProfileParams`, `ProfileUpdateResult`), `DriverDetailsCubit`, `ChangeContactCubit` + `ChangeContactDialog`. `inject_settings.dart`.
- `auth`: Welcome, Login, Sign up → Verify code → Vehicle Details → Sign-up completed, Forgot / Reset password (`auth_routes.dart`). `AuthService` (session in secure storage) is registered as `BaseAuthService`. Vehicle Details (sign-up step 3) lives here, not in a separate `vehicle` feature.
- `static_pages`: Terms, Privacy, Disclaimer, Refund Policy, Copyright, Help (`/static-page`, extra: `StaticPage`); `StaticPageCubit` (cached per page) → `GET /api/webview?status=` → shown in `AppWebViewScreen`. `inject_static_pages.dart`.

TODO: driver features from [driver_app_plan.md](../plans/driver_app_plan.md) (`ride_request`; screens of `rides`, `earnings`, `settings`).
