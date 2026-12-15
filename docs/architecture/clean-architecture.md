# Clean Architecture + BLoC

## Data flow

```
Screen ──event──▶ Bloc ──▶ UseCase ──▶ Repository (abstract)
                                         │
                                         ▼
                                  RepositoryImpl ──▶ RemoteDataSource ──▶ ApiService (Dio)
                                         │                 │
                    Either<Exception,Entity> ◀── Model.fromJson(json)
Screen ◀──state── Bloc (result.fold → emit)
```

## Layer rules

- **domain/** is pure Dart: no Flutter, Dio or JSON imports. Repositories are abstract and return `Either<Exception, T>` (`dartz`).
- **data/** response models `extend` their entity and add `fromJson`. Request models `extend` their param and add `toJson()` + `fromEntity()`.
- Remote data sources: an abstract class + `…Impl`. They call only `ApiService` methods. Every endpoint path is a `static const` in `ApiEndpoints` (`core/network/constants/api_endpoints.dart`), relative to the env base URL.
- Repository impls catch `Exception` and return `Left(e)`.
- Use cases: one class per feature, one method per action.
- Blocs: one folder per bloc; `_event`/`_state` are `part of` the bloc. State has `ApiStatus apiStatus`, `errorMessage` and the data fields, plus `copyWith` (with `clearX` flags for nullable fields).
- DI: `inject_<feature>.dart` registers Bloc (factory), Repository / UseCase / DataSource (lazy singletons). Call it from `ServiceLocator.setup()`.
- Screens: `static const String routeName`; get the bloc via `BlocProvider(create: (_) => getIt<XBloc>())`; register the route in `router.dart` with `appRoute(...)`.

- Dependency direction: `features/` may import `core/`, never the reverse. The one exception is `core/services/navigation_service/router.dart`, which imports screens, so it is **not** in the `services.dart` barrel.

## State management — no `setState`

`setState` is never used (enforced by `test/architecture/no_set_state_test.dart`).

| State | Where it lives |
|---|---|
| Anything loaded, submitted or shared (API data, form submission, selections other widgets read) | Cubit / Bloc in `presentation/bloc/<flow>/`, state with `ApiStatus` |
| App-wide (theme, locale, session) | Global cubits in `core/global/cubits/` |
| Purely visual and local to one widget (obscure-text toggle, expanded/collapsed, a tab index nothing else reads) | `ValueNotifier` owned by the widget + `ValueListenableBuilder` |

- A `StatefulWidget` is fine for owning and disposing `TextEditingController`, `FocusNode`, `ScrollController`, `AnimationController`, `ValueNotifier` — just never call `setState`.
- Rebuild only what changes: `BlocBuilder` / `BlocSelector` with `buildWhen`, or `context.select`.

```dart
// Widget-local visual state, no setState:
final _obscure = ValueNotifier<bool>(true);   // dispose() in State.dispose
ValueListenableBuilder<bool>(
  valueListenable: _obscure,
  builder: (_, obscure, _) => TextField(obscureText: obscure, ...),
);
```

## Offline-first — HydratedBloc cache

No local database. Each feature bloc **is** the cache: it extends `HydratedBloc` / `HydratedCubit`, persists its data (hive_ce, under app support) and restores it synchronously when created. The screen shows the last data on the first frame, then the bloc refreshes from the network.

```dart
class BookingListBloc extends HydratedBloc<BookingListEvent, BookingListState> {
  BookingListBloc({required this.bookingUseCase}) : super(const BookingListState()) {
    on<LoadBookings>(_load);
  }

  Future<void> _load(LoadBookings event, Emitter<BookingListState> emit) async {
    emit(state.copyWith(apiStatus: ApiStatus.loading));      // keeps cached bookings
    final result = await bookingUseCase.getBookings();
    result.fold(
      (e) => emit(state.copyWith(apiStatus: ApiStatus.error, errorMessage: e.toString())),
      (data) => emit(state.copyWith(apiStatus: ApiStatus.success, bookings: data)),
    );
  }

  // Data only — never apiStatus / errorMessage.
  @override
  Map<String, dynamic>? toJson(BookingListState state) =>
      {'bookings': state.bookings.map(BookingModel.fromEntity).map((m) => m.toJson()).toList()};

  @override
  BookingListState? fromJson(Map<String, dynamic> json) {
    final list = json['bookings'];
    if (list is! List) return null;                           // bad cache → start fresh
    return BookingListState(bookings: [for (final e in list) BookingModel.fromJson(e as Map<String, dynamic>)]);
  }
}
```

| Rule | Why |
|---|---|
| `toJson` = data only; `fromJson` → `ApiStatus.initial` | A restore never shows a stale spinner or error |
| Override `id` for per-item blocs (`String get id => bookingId;`) | Each booking caches separately |
| Cache the first page, not every page loaded | The whole state is rewritten on each change |
| UI: data if present; full loader only when empty; failed refresh with data → keep data + alert | "Never looks empty" |
| Forms / login / OTP / payment / sensitive → plain `Bloc` + `// cache: off — <reason>` | Never persist credentials or half-filled forms |
| Bad cached JSON → `fromJson` returns `null` | hydrated_bloc's default `overwrite` discards it, no crash |

**Two HydratedBloc storages** (set up in `bootstrap.dart`):

| Storage | Used by | On logout |
|---|---|---|
| Cache: default `HydratedBloc.storage`, `hydrated_cache/` | every feature bloc | cleared (`storageService.clearUserData()`) |
| Preferences: `preferencesStorage` (DI), `hydrated_preferences/` | `ThemeCubit`, `LocaleCubit` | kept |

Enforced by `test/architecture/offline_first_test.dart`. Network images use Flutter's in-memory image cache (no disk cache package, by decision).

## Animations — Flutter built-ins only

| Need | Use |
|---|---|
| Page change | Theme `pageTransitionsTheme`: Material fade-forwards (Android), Cupertino slide (iOS). Automatic for every `GoRoute`. |
| Content / card / list item appears | `EntranceAnimation` (fade + rise); lists: `delay: AppMotion.stagger(index)` (capped at 8 items) |
| A region switches state (loading → content → error) | `AppAnimatedSwitcher` (cross-fade; give children distinct keys) |
| Size / colour / alignment / opacity change | Implicit widgets: `AnimatedContainer`, `AnimatedOpacity`, `AnimatedSize`, `AnimatedAlign`, `TweenAnimationBuilder` |
| Press feedback | `PressableContainer` |
| Illustration | `lottie` with a designer-provided file |
| Loading placeholder | `skeletonize()` |

- Timings and curves: `AppMotion` only (`instant`, `fast`, `normal`, `slow`, `enter`, `exit` …). Raw `Duration(...)` fails `no_raw_values_test`.
- Performance: animate opacity / transforms (no layout), keep it short, play once, and respect `MediaQuery.disableAnimationsOf` (the `core/motion` widgets do). Write an `AnimationController` only when no built-in or `core/motion` widget fits.
- No animation packages (`animations`, `flutter_animate`, …), by decision.

## Routing

- Each feature exposes its routes (`AuthRoutes.routes`, plus `AuthRoutes.public` for the signed-out set). `core/services/navigation_service/router.dart` composes them.
- Redirects follow the session: `refreshListenable: BaseAuthService.authState` plus `authRedirect()`. Signed out → only public routes (else Welcome); signed in → never public routes (else Home). `/splash` forwards at once, since the native splash covers start-up and the session is restored before `runApp`.
- An unknown location shows `PageNotFoundScreen` (`errorBuilder`), signed in or out: `sessionRedirect` skips it.
- Screens never navigate after login or logout themselves: starting or clearing the session moves the app.
- Route arguments are `@immutable` classes in the feature (`presentation/args/`), passed as `extra`.

## Design tokens

All layout values come from tokens in `core/design_system/tokens/` (import `design_system.dart`). Never use a raw number for spacing, radius, size, duration or opacity in UI. If no token fits, add one.

| Token | Based on | Use |
|---|---|---|
| `AppSpacing` | 4 dp grid (M3 layout) | tokens only (no `16.height` extension; raw numbers in `SizedBox`/`EdgeInsets` fail `no_raw_values_test`); padding via `AppSpacing.allMd` or `child.withPadding(AppSpacing.card)`; `xxs 2 · xs 4 · sm 8 · smd 12 · md 16 · mlg 20 · lg 24 · xl 32 · xxl 40 · xxxl 48 · huge 64`; insets `allMd`, `hMd`, `vMd`, `screen`, `card`; gaps `vGapMd` (Column), `hGapMd` (Row); semantic `screenHorizontal`, `gutter`, `section` |
| `AppRadius` | M3 shape scale | `xs 4 · sm 8 · md 12 · lg 16 · xl 28 · full`; `rMd` (BorderRadius); semantic `button`, `input`, `card`, `chip`, `dialog`, `bottomSheet` |
| `AppElevation` | M3 elevation levels | `level0–5` (0, 1, 3, 6, 8, 12 dp); semantic `card`, `fab`, `dialog` …; `shadows(level, context.colors.shadow)` for custom containers |
| `AppSizes` | M3 + accessibility | `minTouchTarget 48`, icons `iconSm/Md/Lg`, avatars, component heights, border widths, `maxContentWidth` |
| `AppMotion` | M3 motion (`Durations`, `Easing`) | `instant/fast/normal/slow/slower`, curves `standard`, `enter`, `exit`, `searchDebounce` |
| `AppOpacity` | M3 state layers | `hover`, `pressed`, `disabledContent 0.38`, `disabledContainer 0.12`, `scrim` |
| `AppBreakpoints` | M3 window size classes | `context.windowSizeClass` → `compact / medium / expanded / large / extraLarge` |

### Colours and typography (design stylesheet)

**Palette** (`AppColors`, hue names: don't use these in UI) mapped to **roles** (use `context.colors.<role>` or the semantic `AppColors` names):

| Palette | Hex | Role | `ColorScheme` |
|---|---|---|---|
| Black | `#0F0F0F` | primary, text | `primary`, `onSurface`, `inverseSurface` |
| White | `#FFFFFF` | background, surface, on-primary | `surface`, `onPrimary` |
| Light Gray | `#F7F7F7` | muted surface: filled inputs, chips, grouped sections | `surfaceContainer*` |
| Green | `#34C759` | success, "on" toggles | `secondary` / `AppColors.success` |
| Yellow | `#FBBB00` | warning, pending, rating | `tertiary` / `AppColors.warning` |
| Red | `#FF383C` | error, destructive | `error` |

Outlines and dividers have no stylesheet colour. They are black with `AppOpacity` (`outline` 38 %, `outlineVariant` 12 %), so no new hex values are introduced.

**Typography:** Poppins (bundled). Styles carry no colour; the theme applies `onSurface`.

| Stylesheet | Size / weight | Use (`context.text.…`) |
|---|---|---|
| Heading 1 | 28 / 500 | `headlineLarge` |
| Heading 2 | 20 / 600 | `headlineSmall` (also dialog titles) |
| Large Text | 16 / 500 | `titleLarge`, `titleMedium` (app bar titles) |
| Body | 14 / 400 | `bodyMedium`, `bodyLarge` (text fields) |
| Small Text | 14 / 500 | `labelLarge` (Material buttons, tabs, field labels) |

Sizes above Body are one step below the stylesheet (see `decisions.md`, 2026-12-11). `AppButton` labels: `AppTextStyles.button`, 14 / 500.

Roles the stylesheet doesn't define (`display*`, `bodySmall`, `labelSmall` …) keep Material sizes in Poppins. Letter spacing is 0.

**Icons:** only the ones the developer provides, as assets in `assets/svgs/` or `assets/images/`, used through the generated `Assets` class (`Assets.svgs.x.svg(colorFilter: SvgUtils.colorFilter(context.colors.onSurface))` or `UniversalImage`). Never `Icons.*` / `CupertinoIcons.*` or icon packages (enforced by `test/architecture/no_builtin_icons_test.dart`). Missing icon → `// TODO(icon): <name>` and ask.

**Themes:** `AppLightTheme` builds the `ColorScheme`, `TextTheme` and component themes (`component_themes/`, each `light(ColorScheme)`). Dark mode isn't designed: `AppDarkTheme.theme` is null, so the light theme is used everywhere.

Semantic tokens (e.g. `AppRadius.button`) map components to the scale; when the design differs, change the mapping in the token file, not at call sites.

## Core services (registered in `ServiceLocator.setup()`)

| Type | Implementation | Notes |
|---|---|---|
| `BaseNavigationService` | `NavigationService` | global `navigatorStateKey` used by GoRouter |
| `BaseAlertService` | `ToastAlertService` | toasts; needs `ToastificationWrapper` (in `app.dart`) |
| `BaseStorageService` | `HiveStorageService` (async init) | local = Hive box, secure = FlutterSecureStorage; `clearUserData()` on logout (tokens + screen cache) |
| `InternetService` | — (async init) | `isConnected`; toasts on drop / reconnect |
| `PermissionService` | — | request → on denial offers "Open Settings" |
| `BaseDriverPermissionService` | `AppDriverPermissionService` | location + notifications: `requestAll` (dashboard), `settled` (wait before navigating on your own), `ensureForRide` (blocks Enroute / Start Ride) |
| `ApiService` | `DioApiService` + interceptor chain | see below |
| `BaseAuthService` | registered by the **auth feature** | `token`, `isAuthenticated`, `refreshToken()`, `clearSession()` |

Shortcuts in `injection_container.dart`: `navigationService`, `alertService`, `storageService`, `apiService`.

## Networking and errors

`DioApiService` does only transport (base options from env, HTTP calls) and error mapping. Cross-cutting behaviour is a chain of single-purpose interceptors in `core/network/interceptors/`, composed in `ServiceLocator._createApiService()` and run in this order:

| # | Interceptor | Job |
|---|---|---|
| 1 | `ConnectivityInterceptor` | Rejects immediately while offline (`InternetService.isConnected`). |
| 2 | `AuthTokenInterceptor` | Adds `Authorization: Bearer <token>` from `BaseAuthService.token`, read per request. |
| 3 | `UnauthorizedInterceptor` | On 401 for an authenticated request: if the token already changed, retry; else `refreshToken()` **once** (parallel 401s share it) and retry; if refresh fails or the retry is 401 again, `clearSession()` once and show the server message / `kSessionExpired`. 401s without a token (e.g. wrong login password) pass through. |
| 4 | `LoggingInterceptor` | Logs request / response / error via `AppLogger` (tag `HTTP`), masks auth/cookie headers and password/token/OTP fields, truncates long bodies. |

**Adding an interceptor:** create `core/network/interceptors/<name>_interceptor.dart` (extend `Interceptor`, take dependencies as constructor callbacks — no `getIt` inside), export it from `interceptors.dart`, insert it in the list in `injection_container.dart` at the right position, add a test in `test/core/network/interceptors/`.

**Token refresh:** `BaseAuthService.refreshToken()` must call the refresh endpoint with a **separate bare `Dio`**, never `ApiService` — otherwise the refresh request hits the same interceptor and waits on itself. Return false if the backend has no refresh endpoint; the user is then signed out on 401.

Errors:
- Every failure is thrown as an `AppExceptions` subclass whose `toString()` is a user-facing, localized message (server `message`/`msg`/`error(s)` via `ApiErrorParser`, else a generic string). Blocs put `e.toString()` in `errorMessage`.
- `RequestCancelledException` means the caller cancelled it — blocs should ignore it and not show an error.
- Request bodies: `RequestModel.toJson()` → `.removeNullOrEmpty()` so optional fields are not sent.

## Logging

One entry point: `AppLogger` (`core/services/logger_service/app_logger.dart`).

```dart
AppLogger.debug('Loaded ${items.length} bookings', tag: 'Booking');
AppLogger.error('Payment failed', tag: 'Payment', error: e, stackTrace: s);
```

- **Never** `print`, `debugPrint`, `dart:developer` or `package:logger` — `test/architecture/no_raw_logging_test.dart` fails if you do. Only `ConsoleLoggerService` imports `package:logger`.
- Static facade (not GetIt) so it works in `bootstrap.dart`, the bloc observer and global error handlers before DI exists.
- Backends implement `BaseLoggerService`; `AppLogger.init([...])` swaps them. Default: `ConsoleLoggerService` — pretty console output in debug/profile, **silent in release**. A crash-reporting backend (e.g. Crashlytics, after Firebase) is added as a second backend in `bootstrap.dart`.
- `bootstrap.dart` routes `FlutterError.onError` and `PlatformDispatcher.onError` to `AppLogger.error`; `AppBlocObserver` logs state changes (debug) and bloc errors.
- **Startup report:** after DI, `ServiceLocator.logStatus()` logs each service: ✓ ready (implementation · detail such as online/offline · init time), ○ lazy (not created yet; the report never forces creation), – not registered. It also logs the total startup time. Each async service's init is timed, and a failing one is logged by name before startup fails. Env values are never printed.
- Use a `tag` per area (`HTTP`, `Auth`, `Bloc`, feature name). Never log secrets or full personal data.
- Tests: `AppLogger.init([RecordingLogger()])` to assert on or silence logs.

## Focus nodes and controllers

The screen's `State` owns them; children receive them. Every one is disposed.

```dart
class _SignInScreenState extends State<SignInScreen> {
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(children: [
    CustomFormField(
      controller: _phoneController,
      focusNode: _phoneFocus,
      textInputAction: TextInputAction.next,
      onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
    ),
    PasswordField(focusNode: _passwordFocus),
  ]);
}
```

- Applies to `FocusNode`, `TextEditingController`, `ScrollController` and `PageController`. Never create one inline (`focusNode: FocusNode()`), in `build`, in a `StatelessWidget` or in a bloc.
- Shared widgets take `focusNode` / `controller` parameters and never create their own.
- Enforced by `test/architecture/disposables_test.dart`. Disposing the field is all it takes; the screen's `State` creating it isn't a `setState` concern.

## Strings outside widgets

Widgets use `context.l10n`. Code without a `BuildContext` (validators, network, services) uses `appL10n` (`core/localization/app_l10n.dart`), which falls back to English when no navigator is mounted (unit tests). Form fields use `validator: AppValidators.email` etc.

## Loading — `AppLoadingIndicator`

The only spinner: `AppLoadingIndicator(size: small | medium | large, color:)`, or `.page()` for a centred, large loader. `AppButton` uses it for `isLoading`. Raw `CircularProgressIndicator` / `LinearProgressIndicator` / `CupertinoActivityIndicator` fail `single_loader_test`. Placeholders for content still to come use `skeletonize()`.

## Text fields

| Widget | What |
|---|---|
| `CustomFormField` | Optional label above, then a filled pill field (theme `inputDecorationTheme`) with an optional provided-asset `prefixIcon` / `suffixIcon`. `nextFocusNode` moves focus on submit and sets the keyboard action to next (otherwise done). |
| `EmailField` | Label "Email address", email icon, email keyboard and autofill, `AppValidators.email` |
| `PasswordField` | Label "Password", lock icon, eye / eye-slash toggle (`ValueNotifier`, key `common_passwordField_visibilityToggle`), password autofill, `AppValidators.loginPassword` (pass `AppValidators.password` + `AutofillHints.newPassword` on sign-up). **Confirm password:** `PasswordField.confirm(passwordController: _password)`, which uses the confirm label/hint, a must-match validator and new-password autofill. |

| `PhoneField` | Label "Phone number", phone icon and keyboard, digits only (max 15), `AppValidators.mobile` |
| `AppSelectField` | Tap-to-choose field (date/time, hours, lists): shows `value` or `hintText` with ⌄, `onTap` opens the picker, validates `value`. Built on `InputDecorator` with the same theme, so it needs no controller. |
| `FieldTitle` | Separate title above a field; screens place it, fields have no title |

Hint-only inputs (Current Location, Pickup / Dropoff) and card inputs (number, holder, expiry, CVV) are plain `CustomFormField`s (`hintText`, `inputFormatters`, `readOnly + onTap` to open a search screen).

The screen owns and disposes the `controller` / `focusNode` and passes them in. Build new specialised fields on `CustomFormField`.

**`AppTile`:** a light-gray tile with optional `leading`, `title`, optional `subtitle` and `trailing`, tappable via `onTap`. `shape: pill` (default; places) or `card` (payment methods, help options). One component for saved/recent places, the profile menu, payment methods and help options.

## OTP — `OtpField`

`OtpField(controller:, focusNode:, onCompleted:)` shows `AppConstants.otpLength` boxes. The active box gets a yellow outline and cursor, empty boxes show a dash, and the error state is red. It's one hidden `TextField`, so keyboard, paste, backspace and SMS autofill (`oneTimeCode`) are native. It validates with `AppValidators.otp` inside a `Form`. Appium key: `common_otpField_input` (type the whole code). The resend timer below it is a separate component (to do).

## Checkbox — `AppCheckbox`

`AppCheckbox(value:, onChanged:, label:)`: a 24 dp rounded square. Off: light outline. On: filled black with a white check mark (`assets/svgs/check.svg`). The whole row is tappable and only as tall as its content (no 48 dp slack, so screens set the gaps); `onChanged: null` disables it. The value lives in a bloc/cubit. Screen readers get the checked state and label.

## Round buttons and dialogs

- **`AppCircleButton`:** a white circle with a soft shadow and a provided icon. `.close()` (red ✕, key `common_shared_closeButton`) closes dialogs and sheets; `.back()` (←, key `common_shared_backButton`) is the app's back button. Screen-reader labels default to the platform's "Close" / "Back".
- **`AppDialog.show(context, icon:, title:, message:, confirmLabel:, cancelLabel:, tone:, ringedIcon:)`** returns `true` for the main action and `false` for cancel, close or tapping outside. `tone: destructive` gives a red badge and button; `neutral` gives a gray badge and black button. `ringedIcon: false` gives a single circle (Logout). Without a context (blocs, services), use `getIt<BaseDialogService>().confirm(...)`.

## Buttons — `AppButton`

All app buttons use `AppButton` (`core/widgets/buttons/app_button.dart`): a pill-shaped button, 52 dp tall everywhere (`AppSizes.buttonHeight`, no per-button override; Material button themes use the same height), full width by default, labelled in `AppTextStyles.button` (14/500), with press feedback from `PressableContainer`.

| Variant | Look | Use |
|---|---|---|
| `AppButton.primary` | black, white label | main action (Login, Share Ride) |
| `AppButton.destructive` | red, white label | destructive action (Cancel Ride) |
| `AppButton.secondary` | light gray, thin border, dark label, optional `icon` | alternatives, social sign-in |

- `onPressed: null` disables it (dimmed to `AppOpacity.disabledContent`). `isLoading: true` swaps the label for a spinner and blocks taps.
- `icon` is a provided asset widget. Side by side: `expand: false` inside `Expanded`.
- Material buttons stay themed for system dialogs, but screens use `AppButton`.

## Tappable items — `PressableContainer`

Custom tappable items (cards, tiles, list rows, images, containers, icons) use `PressableContainer` (`core/widgets/pressable_container.dart`):

```dart
PressableContainer(
  onTap: () => context.push(BookingDetailScreen.routeName),
  onLongPress: _showActions,          // optional
  semanticLabel: 'Open booking',      // when the child has no text
  child: BookingCard(booking: booking),
)
```

- Press feedback: scales to 0.95 (`AppMotion.instant`) and springs back. Plays platform tap/haptic feedback. Exposed as a button to screen readers. `onTap: null` (and no `onLongPress`) means inert.
- No `InkWell` / `InkResponse`, and no `GestureDetector` with tap callbacks (drag/pan detectors are fine). Material buttons keep their themed feedback; don't wrap them.
- Enforced by `test/architecture/pressable_taps_test.dart`.

## Class shape

| Kind | Shape | Lifetime |
|---|---|---|
| Static holders: tokens, constants, utils, validators, theme builders | `@immutable abstract final class` + private `const ClassName._();`, static members only | none (never instantiated) |
| Services, interceptors, data sources, repositories, use cases | normal class behind a `Base…` / abstract contract | **singleton** in GetIt (`registerLazySingleton` / `registerSingletonAsync`) |
| Blocs / cubits | normal class | **factory** in GetIt (new per screen) |
| Value classes: models, entities, params, request models, states, events, args, responses, exceptions | `@immutable`, all fields `final`, `const` constructor where possible | created freely |

- Construct services and interceptors only in `injection_container.dart` / `inject_<feature>.dart`. Everywhere else resolve them (`getIt<X>()` or the shortcuts `apiService`, `alertService` …). No hand-rolled `static instance` singletons; GetIt singletons can be replaced in tests. Exceptions: `AppLogger` and `EnvironmentConfig` (needed before DI).
- `@immutable` comes from `package:meta/meta.dart` in pure-Dart files (the domain layer must not import Flutter), or from `package:flutter/foundation.dart` in Flutter files. Widget `State<T>` classes are exempt.
- Enforced by `test/architecture/class_shape_test.dart` (static-only ⇒ `abstract final` + `ClassName._()`, services built only in DI, `@immutable` on value classes and static holders).

## Reuse first

Before creating anything or using a raw value, search for an existing implementation: tokens, extensions, utils, validators, mixins, `core/widgets`, services, ARB keys, `ApiEndpoints`, other features.
1. It exists: use it.
2. Something close exists: extend it (new token / parameter / method / variant / ARB key in the existing file).
3. Nothing fits: create it in the shared place (`core/` when reusable), add it to the barrel, then use it.

No duplicate helpers or widgets, and no raw values in place of an existing token or string.

## Code style and lints

`analysis_options.yaml` = `flutter_lints` + strict typing (`strict-casts`, `strict-inference`, `strict-raw-types`) + extra lints. Generated code (`lib/generated/`, `*.g.dart`, `app_localizations*.dart`) is excluded.

- Imports inside `lib/` are **relative** (`prefer_relative_imports`); import a `core/` folder through its barrel (`core/services/services.dart`), not individual files.
- Single quotes, `const` wherever possible, `final` locals, sorted directives.
- No un-awaited futures (`unawaited_futures`); wrap fire-and-forget calls in `unawaited(...)`.
- `dart fix --apply` fixes most lint findings automatically.

## Naming

| Item | Convention | Example |
|---|---|---|
| Files | `snake_case.dart` | `login_screen.dart` |
| Feature DI | `inject_<feature>.dart` → `inject<Feature>()` | `injectBooking()` |
| Remote DS | `<Feature>RemoteDataSource` + `…Impl` | |
| Repository | `<Feature>Repository` / `<Feature>RepositoryImpl` | |
| Use case | `<Feature>UseCase` | |
| Entity / Param | `<Thing>Entity`, `<Thing>Params` | |
| Model | `<Thing>Model`, `<Thing>RequestModel` | |
| Bloc folder | `bloc/<flow>/` | `bloc/login/` |
| Screen | `<Name>Screen` + `static routeName` | |
| Abstract service | `Base<Name>Service` | `BaseAlertService` |
| Enums | one per file in `core/enums/`, with its UI text/colour extension in the same file | widget-variant enums, `AppTone`, `ApiStatus` stay with their owner |

## New feature checklist

1. Write `docs/plans/<feature>_plan.md` (template in `docs/templates/`); implement after it's approved.
2. Create `lib/features/<feature>/` with `data/`, `domain/` and `presentation/`.
3. Endpoint paths in `ApiEndpoints`.
4. Domain: entities/params, abstract repository, use case.
5. Data: request/response models, remote data source (abstract + Impl), repository impl.
6. Presentation: bloc/event/state, screens (`routeName`), widgets.
7. `inject_<feature>.dart` → call from `ServiceLocator.setup()`.
8. Routes in `router.dart`.
9. Strings in every `.arb` file.
10. Appium keys: `core/widget_keys/<feature>_widget_keys.dart` (`<Feature>WidgetKeys`), export it from `core/widget_keys/widget_keys.dart`, add a wiring test, run `python3 tool/generate_key_mapping.py` (see `docs/project/widget-keys.md`).
11. Update the KB (folder-structure feature list, any new conventions).
