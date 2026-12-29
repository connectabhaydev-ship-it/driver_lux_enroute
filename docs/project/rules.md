# Working rules — Lux Enroute driver app

Driver app of Lux Enroute. The customer app (`../customer_lux_enroute`) shares the same structure, flavors and rules. The knowledge base is in `docs/` (start at `docs/README.md`).

## No tool names in project files
- Never write the name of any code-generation or assistant tool in code, comments, tests, scripts, docs, file names or commit messages.
- These rules live in `docs/project/rules.md`, the single source of truth. Editor- or tool-specific config files stay local (git-ignored via `.git/info/exclude`) and only point here. They are never committed or referenced.

## Working efficiently (save tokens)
- Read only what the task needs: `grep`/`sed -n` for the relevant lines, never whole large files. Don't re-read a file you just edited.
- Batch related edits into one step. Run `flutter analyze` / `flutter test` once at the end of a change, not after every edit. Pipe output through `tail` / `grep` to keep it short.
- Skip exploratory checks whose answer is already in the KB or this file.
- Planted-violation checks are for **new** rule tests only.
- **Don't build APKs, app bundles or IPAs.** The developer builds and tests them manually. `flutter analyze` + `flutter test` are the done check.
- Replies: short. Say what changed, what was verified, and what's open. No restating the request, and no long tables unless asked.
- **One task per session.** Every turn re-sends the whole conversation, so long sessions are the biggest cost. Start a fresh session (or clear it) after each committed task, and compact when a session gets long. Durable facts go in the KB, not the chat.
- Keep tool output small: scripts print only a one-line result (`ok` / counts), never echo file contents. List reference-project folders with `ls`/`grep -l`, not full dumps. Cap noisy commands with `| tail -20`.
- Prefer `Edit` for small changes; use a script only for many mechanical edits at once.
- **Designs are a visual reference, not the full spec.** Match a design's look, but it never holds every field: a screen backed by an API includes **every field the API offers** (required and optional), even if the design doesn't show it, with required/optional exactly as the API doc says. Don't add unrelated extras (refactors of other screens, features the API doesn't have). Leave interactions neither the design nor the API defines as `// TODO(<feature>): …` and list them in the reply as open.
- **UI-only work: docs stay minimal.** A plan of 2–3 bullets at most; add a rule only when the screen introduced something important and reusable.
- **Docs: small and only what matters.** Write only the docs the rules require (plan, decisions, KB updates). A plan is a few short bullets (goal, routes/files, open questions), and a decision is 1–3 lines. No essays, no repeating what the code or another doc already says.

## Check, don't assume
- Before saying how an existing feature behaves (or suggesting a change that depends on it), read its code first, then answer. Never answer from memory or a guess; if something can't be checked here (backend, customer's device), say so.

## Reference projects
- **pcs** (the template this app's structure came from): `~/Documents/Personal/pcs`. Use it as a reference **only when the developer asks**, and never copy project-specific code from it.
- **Zippiee driver app** (source of the widget-key system and `tool/` scripts): `~/AndroidStudioProjects/zippiee/zippiee_mobile_driver`.

## Code from elsewhere: review and fix
- Any code taken from elsewhere (pcs, Zippiee, docs, snippets, older files in this repo) is **reviewed for bugs before it's added**. Look for:
  - un-awaited or hanging futures;
  - missing `dispose`;
  - null or cast errors;
  - wrong colours or values;
  - leaked secrets or logs;
  - deprecated APIs;
  - rule violations (raw values, `setState`, icons …).
- Fix the bugs, adapt the code to this project's rules, and list what was fixed in the reply (and in `decisions.md` if it's significant). Never copy code verbatim just because it works elsewhere.

## Design principles: DRY and SOLID
Every change follows **DRY** (one source of truth for each piece of logic, value or widget; extract instead of copying) and **SOLID**:
- **S, single responsibility:** a class or module has one job and one reason to change (a screen renders, a bloc holds state, a repository maps data, a service owns one concern).
- **O, open/closed:** extend behaviour by adding (a parameter, a variant, a subclass, an interceptor) without editing working code.
- **L, Liskov substitution:** every implementation can stand in for its contract (`BaseStorageService`, `BaseAuthService`, `ApiService` …) without callers noticing.
- **I, interface segregation:** keep contracts small and focused; split a large interface rather than forcing clients to depend on methods they don't use.
- **D, dependency inversion:** depend on abstractions (`Base…` contracts, abstract repositories and data sources), not concrete classes. Concrete types are wired only in DI.

## Reuse first: check before you create
Before writing anything new or using a raw value, search the code for something that already does it:
- tokens (`core/design_system/tokens/`), extensions, utils, validators, mixins, widgets, services, l10n strings, `ApiEndpoints`;
- an existing feature that solved the same problem.

For UI, start with the components catalog `docs/project/components.md`.

Then, in order:
1. **It exists:** use it.
2. **Something close exists:** extend it. Add a token, a parameter, a method, a variant or an ARB key to the existing file instead of creating a parallel one.
3. **Nothing fits:** create it in the right shared place (`core/` if more than one feature can use it), add it to the barrel, then use it.

Never duplicate a helper, widget or value. Never fall back to a raw value (number, colour, string, URL) because looking was skipped. Mention in your reply what you reused or extended.

**The customer app is the reference for all development.** `../customer_lux_enroute` is the source of truth for look and behaviour: layouts, card and panel styles, button groups, spacing, dividers, system-bar handling and flows. During any build or fix (not only new screens), open the matching customer file first and match it; never redesign something the customer app already has. A driver screen differs only where its design clearly does.

**Driver app: copy from the customer app first.** Before building a screen, bloc, model, widget, key file or test, check `../customer_lux_enroute` on its **latest branch** (`git branch --sort=-committerdate`), quickly but thoroughly. If it's already built there, copy it and adapt it (driver endpoints, driver key prefix, bug review) instead of re-creating it.
- Don't invent anything the customer app already has: reuse its widgets, sizes, paddings, tokens, strings and flows exactly (e.g. a menu row keeps the customer tile's height: `AppSizes.menuIconBoxSm` icon box + `AppSpacing.vSm`). Change only what the driver design clearly differs in.

**Driver's point of view.** This is the driver app: every label, status and message speaks to the driver about their own rides ("Accepted", "On the way to pickup", "Rejected"), never the rider's wording copied from the customer app ("Driver assigned", "Driver on the way"). Copy the customer's layout and flow, then reword it for the driver. UI text says **"ride", never "trip"** (Start Ride, Complete Ride, "Riding"); `trip` stays only in code names and API fields. Ride statuses come from `Ride.tripStatus` (the driver's own answer first, then the booking status).

**Rider privacy.** The rider's personal details (name, phone, photo) show only while the ride is ongoing for the driver: accepted, en route, arrived or on trip (`TripStatus.showsRiderDetails`). Completed, cancelled, rejected and history rides never show them. Exceptions: an open offer shows the name only (no phone), and the rate-rider screen right after the trip shows the name and photo.

**Never change the customer app from this project.** `../customer_lux_enroute` is read-only here: read and copy from it, never edit, commit or run scripts that write to it.
- If something in the customer app is wrong (a bug, a rule violation, a missing fix the driver app has), **tell the developer first** and don't copy the bug into the driver app.
- Then add it to `docs/project/customer-fixes.md` (what, where, fix, driver reference). The developer hands that doc to the customer team, who fix it in their project.

**Designs may contain mistakes** (wrong button text, copied hints, fields the API doesn't match). The API doc and these rules win. Fix obvious slips, ask about real conflicts, and list both in the reply.

## Knowledge base (KB) — always maintain it
- Read the relevant KB docs before changing structure, flavors, env, dependencies or conventions.
- Every change that affects any of these updates the matching doc **in the same commit**:
  - folders / new feature → `docs/project/folder-structure.md`
  - flavors, IDs, env keys → `docs/project/environments.md`
  - packages / toolchain versions → `docs/project/dependencies.md`, `docs/project/setup.md`
  - architecture / naming conventions → `docs/architecture/clean-architecture.md`
  - any non-obvious choice → a dated entry in `docs/project/decisions.md`
- Update the `Last updated` date and the Status table in `docs/README.md` when they change.
- New feature: write `docs/plans/<feature>_plan.md` from `docs/templates/plan-template.md` first; implement only after it's approved.
- Never leave the KB describing something the code no longer does.

## Shared structure with the driver app
- Customer and driver use the same `lib/` layout, flavors, toolchain and rules (`docs/project/shared-structure.md`).
- A change to shared structure or conventions here is listed in `docs/project/customer-fixes.md` for the customer team to mirror. Never edit the customer app from here.

## Structure
- Follow `docs/project/folder-structure.md` exactly. Feature code lives in `lib/features/<feature>/{data,domain,presentation}` plus `inject_<feature>.dart`.
- Layering: Screen → Bloc → UseCase → Repository → DataSource → ApiService (`docs/architecture/clean-architecture.md`).
- Every `core/` subfolder has a barrel (`<folder>.dart`); add new files to it.
- Colours, font and text styles come from the design stylesheet (`AppColors`, `AppFonts`, `AppTextStyles`, mapped into `AppLightTheme`). Never add a colour or text style that isn't in the stylesheet; derive from the palette with `AppOpacity` if needed. In widgets, read them from the theme (`context.colors`, `context.text`), never `Color(0x…)` or a raw `TextStyle`.
- Dark mode is not designed yet. Don't invent a dark palette.
- **Never add icons yourself.** No `Icons.*`, no `CupertinoIcons.*`, no icon packages, no downloaded or generated icon files (app launcher icon included). The developer provides every icon as an asset (`assets/svgs/`, `assets/images/`), used through the generated `Assets` class. If a screen needs an icon that hasn't been provided, leave a clearly marked `// TODO(icon): <name>` placeholder and ask for it. `test/architecture/no_builtin_icons_test.dart` enforces this.
- Remaining stub files in `core/` (styled widgets …) are filled in manually. Do not implement a stub unless asked.
- Layout tokens are defined (Material 3): `AppSpacing`, `AppRadius`, `AppElevation`, `AppSizes`, `AppMotion`, `AppOpacity`, `AppBreakpoints`. Never hard-code a spacing, radius, size, duration or opacity in UI; use a token. If none fits, add one to the token file rather than using a raw number.
- **Size with padding, not fixed heights.** Let content plus padding (spacing tokens) set a widget's size. Use a fixed `height`/`width`/`SizedBox` only when the design truly needs an exact size (avatars, icons, touch targets, image boxes), so text scaling and long text never overflow or clip.
- Durations and curves use `AppMotion` only (no raw `Duration(...)`).
- Spacing uses tokens only: gaps `AppSpacing.vGapMd` / `hGapMd`, padding `AppSpacing.allMd` / `hMd` / `screen` or `child.withPadding(AppSpacing.card)`. There is no `16.height`-style extension, on purpose. `test/architecture/no_raw_values_test.dart` fails on raw numbers in `SizedBox` / `EdgeInsets` and raw `Duration(...)`, except in token files, `core/constants/` and `core/network/constants/`.

## Class shape
- **Static-only classes** (tokens, constants, utils, validators, theme builders): `@immutable abstract final class` with a private `const ClassName._();` as the first member. Never instantiated or subclassed; access as `ClassName.member`.
- **Services, interceptors and data sources are singletons owned by GetIt** (`registerLazySingleton` / `registerSingletonAsync`). Construct them only in `injection_container.dart` or `inject_<feature>.dart`; resolve them everywhere else (`getIt<X>()` or a shortcut). No hand-rolled `static instance` singletons. The only exceptions are `AppLogger` and `EnvironmentConfig`, which must exist before DI.
- **Blocs are registered as factories, not singletons.** One instance per screen, so state never leaks between screens.
- **`@immutable` with all fields `final`** on every value class: models, entities, params, request models, bloc states and events, navigation args, responses, exceptions. Use a `const` constructor where possible. Import `immutable` from `package:meta/meta.dart` in pure-Dart files and the domain layer (Flutter files get it from `foundation`/`widgets`). Widget `State<T>` classes are exempt.
- `test/architecture/class_shape_test.dart` enforces all of the above.

## Flavors and env
- Three flavors: `development`, `staging`, `production`. IDs: `com.luxenroute.driver.dev`, and for staging and production (one store app) `com.luxenroute.driver` on Android, `com.luxdc.ios` on iOS (the live App Store app). Never submit a staging build for App Store review.
- Always run and build with all three flags for the same flavor: `--flavor <f> -t lib/main_<f>.dart --dart-define-from-file=env/.env.<f>`. Prefer the scripts, which do this for you, check the env file and regenerate env classes first:
  - `tool/run.sh <dev|staging|prod> [debug|profile|release] [args]`
  - `tool/build_flavor.sh <dev|staging|prod> <apk|appbundle|ipa> [args]`
- Development and staging show a corner banner (DEV / STAGING, `lib/app/flavor_banner.dart`). Production shows none. Flutter's DEBUG banner is off.
- Every URL, key or secret lives in `env/.env.<flavor>` only and is read through `EnvironmentConfig.instance`. Never hard-code one in Dart, Gradle, xcconfig, `Info.plist` or `AndroidManifest`.
- New key: follow the checklist in `docs/project/environments.md`; add it to `env/.env.example` with a placeholder value only.
- Never commit `env/.env.<flavor>` files and never print key values.
- Startup code goes in `lib/app/bootstrap.dart`, never in the `main_<flavor>.dart` entry points.

## Appium widget keys (standing rule)
Same system as the Zippiee driver app. It applies to every task that adds or changes UI: new screens, sheets, dialogs and widgets, or edits to existing ones.

1. **Every new or changed widget gets keys.** Add an entry for everything a test would find, tap, type into or read, then wire it in with a `key:` argument only, with no UI or behaviour change. Where it goes:
   - all keys live in **one folder**, `lib/core/widget_keys/`, one file per feature: `<feature>_widget_keys.dart` → `<Feature>WidgetKeys` (values prefixed with the feature name in lowerCamelCase);
   - shared widgets: `common_widget_keys.dart` → `CommonWidgetKeys` (values prefixed `common_`);
   - a new file is exported from the barrel `lib/core/widget_keys/widget_keys.dart`, the single import for all keys;
   - no inline `Key('…')` / `ValueKey('…')` anywhere else.
   - Naming: `<feature>_<screen>_<element><Type>`, with lowerCamelCase parts (e.g. `auth_signIn_phoneField`).
   - Every page root (`Scaffold`) gets `<feature>_<screen>_page`.
   - Shared widgets use the `common_` prefix and set their key as a default (e.g. a back button defaults to `common_shared_backButton` unless one is passed).
   - List items use a stable id from the data (booking id, vehicle id) through a key builder, never an index.
   - Keep the file format: `// ══ Feature:` / `// ── Screen: <name> | <path>` headers and a `/// Element | Widget | Action` line above each key.
   - Guide: `docs/project/widget-keys.md`.
2. **Mark new keys with a date.** A key added after the first rollout (2026-12-01) ends its doc line with `| added YYYY-MM-DD`. For a rename, use `| added YYYY-MM-DD, renamed from <old key>`.
3. **Regenerate the mapping in the same change:** `python3 tool/generate_key_mapping.py`. It updates `docs/appium_keys_mapping.md` and `.xlsx`.
4. **Removing or renaming a key needs approval first,** because Appium tests may depend on it. If approved, leave `// removed YYYY-MM-DD: <key value> (<reason>)` in that screen's section.
5. **Done check:**
   - the keys exist and are wired;
   - a `<Feature>WidgetKeys are wired` widget test finds them (`test/features/<f>/presentation/<f>_widget_keys_test.dart`);
   - `test/architecture/widget_keys_rules_test.dart` passes (unique values, naming, feature prefix, barrel export, no inline keys, mapping up to date);
   - the md and xlsx are regenerated.

   The final message lists the keys added.

## No hard-coded text
- Every user-facing string (labels, hints, titles, messages, buttons, errors, screen-reader labels) is an ARB key in `lib/core/localization/l10n/app_en.arb`. Read it with `context.l10n.kKey` in widgets, or `appL10n.kKey` without a context. Run `flutter gen-l10n` after adding keys.
- `AppStrings` holds only non-translatable symbols (e.g. the OTP dash). Logs, widget keys and exception messages are not UI text.
- Data from the API or env is passed through as-is. Never write literal UI words, even as placeholders.
- `test/architecture/no_hardcoded_text_test.dart` fails on literal text in `Text(...)` or in user-facing parameters (`label`, `hintText`, `title`, `message`, `semanticLabel` …).

## Enums
- Use an enum wherever a value has a fixed set of options (statuses, types, tabs, modes, purposes). No bool pairs, raw strings or int codes for them.
- App enums (data and state) live in `lib/core/enums/`, one per file, exported from `enums.dart`. Features never declare their own.
- Exceptions stay beside their owner: a widget's own variant enum (`AppButtonVariant`, `AppLoadingSize` …), design tokens (`AppTone`, `WindowSizeClass`), `ApiStatus` (`core/network`), `LogLevel`, `AppEnvironment`, `SupportedLanguage`.
- Simple checks are getters on the enum (`TripStatus.isUpcoming`). UI text, tone and colour are an extension in **the enum's own file** (`TripStatusX` in `trip_status.dart`: `status.label(l10n)`, `status.tone`, `status.color(colors)`), never in a shared extensions file. Don't repeat a `switch` on an enum in widgets.
- `test/architecture/enums_location_test.dart` enforces this.

## Form field titles
- A field's title is a separate `FieldTitle` widget placed by the screen above the field. Fields (`CustomFormField`, `EmailField`, `PasswordField`, `PhoneField`, `AppSelectField`) never carry their own title.
- **Every input field has a hint.** Always pass `hintText` (an ARB key), notes and multi-line fields included, even if the design leaves the field empty. Reuse the customer app's hint text when it has one, and end it with "(optional)" when the field is optional.
- **No helper text under fields.** Don't add hint/rule lines below a field (e.g. "*Use at least 8 characters."), even if a design shows one; no `helperText` either. Requirements are reported by the field's validator error only.

## Form validation errors
- **Validation errors show under the field, never in a toast.** Text and select fields use their `validator`; anything else that is required (photo, image card, checkbox) has an `InlineError` right below it (`core/widgets/text_fields/`).
- Submit checks everything in one pass, so all errors show at once, and each clears as soon as its item is fixed. On a form longer than the screen, submit also scrolls to the first error.
- Error toasts are for API and device failures only. Sole exception: a missing item that isn't on the screen.

## Cancel and reject actions
- Cancel, reject and decline are **low priority**: on a screen they are a red text link, never a filled or outlined button: `AppTextLink(color: colors.error, style: AppTextStyles.button)`, centred, **below** the primary button, with no gap between them (the link's line height spaces it). Giving up a ride uses `CancelRideLink`, which adds the spinner (Ride Details, Active Ride); the request card uses the same link, `DeclineRideLink`; Ride Request and the ride offer dialog have their Reject link (the dialog's is a `DeclineRideLink`).
- The text is **always red** (`colors.error`), in dialogs too: `AppDialog`'s `cancelLabel` does this. Only a postpone action ("Update Later", accent tone) is yellow.
- Exception: the confirmation step itself (`AppDialog`: "Yes, Cancel", "Yes, Reject") keeps its buttons.

## Toasts
- A user-triggered action that succeeds (send/resend code, reset password, save, submit …) shows `alertService.showSuccessMessage(...)` wherever it fits the UX. Failures show `showErrorMessage` (form validation never does, see "Form validation errors").
- Use the server's readable message when it has one (a string `data`, else `message`). When the API returns only "Success", use an ARB string.
- No toasts for OTP verification success, silent refreshes, background loads or plain navigation. A repeated identical message must still show (clear it in state first), and a toast must not re-fire on an unrelated state change.

## Loading indicators
- Every spinner is `AppLoadingIndicator` (`core/widgets/app_loading_indicator.dart`): `small` / `medium` / `large`, `.page()` for a screen or section, `color:` on dark backgrounds. Don't build or use another loader (`CircularProgressIndicator` etc.). `test/architecture/single_loader_test.dart` enforces this.
- **Component loading uses a skeleton shimmer, not a spinner.** While a card, list, tile, text, image or section loads its content, wrap the real widget in `.skeletonize(loading: …)` (`core/extensions/widget_extensions.dart`, Skeletonizer) and feed it placeholder data of the same shape, so the layout doesn't jump. When the skeleton is a separate widget (a placeholder list), swap with `SkeletonSwitcher` (`SkeletonSwitcher.sliver` in a `CustomScrollView`), never a bare `if (loading)`: that flashes. Never put an `AppLoadingIndicator` in place of content.
- Spinners (`AppLoadingIndicator`) are only for actions (button submitting, pull to refresh, a blocking `AppLoadingOverlay`) and for a whole screen with no layout to mimic.

## Route stops
- `RouteStops` centres each dot on its caption's first line: a box the caption's measured line height (`TextPainter` with the caption style and `MediaQuery.textScalerOf`), never a fixed gap, so it stays aligned at any text scale. Matches the customer app.

## Empty states
- An empty list or screen shows `AppEmptyState`, **centred in the space left** below whatever sits above it (tabs, a summary card). In a `CustomScrollView` use `SliverEmptyFill(bottom: context.bottomInset, child: AppEmptyState(...))` with no spacer sliver after it; in a `Column` put it in `Expanded`. Never in a `SliverToBoxAdapter` (it sticks to the top).

## Images
- Every image (PNG or SVG; asset, network, file or memory) is shown with `UniversalImage` (`core/widgets/universal_image.dart`). For assets, pass the generated path: `UniversalImage(path: Assets.images.x.path)`.
- Don't call `Image.asset` / `Image.network` / `Image.file` / `Image.memory`, `SvgPicture.*` or the generated `.image()` / `.svg()` directly, and don't build another image widget. If `UniversalImage` lacks something, extend it.
- Without a `semanticLabel` the image is decorative and hidden from screen readers. Pass one when the image carries meaning.
- **Precache large images and SVGs.** Every large raster image (backgrounds, banners, full-screen artwork) and every SVG on the first screens after launch is added to `PrecacheAssets.paths` (`core/constants/precache_assets.dart`). `bootstrap.dart` precaches them at startup with `UiUtils.precacheAssets`, without waiting for it. They then appear on first frame, without a pop-in.
- **Network images are cached on disk.** `UniversalImage` shows raster URLs with `cached_network_image`, so a photo (profile, vehicle, documents) shows on the next launch and offline without downloading again. Never bypass it with `Image.network` / `NetworkImage`. Network SVGs are not disk-cached yet.
- **Cache wherever possible, like the customer app.** Screen data (HydratedBloc / session, see "Offline-first") and network images are both cached; a new kind of remote content gets a cache too, or a `cache: off` reason.

## Tappable items
- Every custom tappable item (card, tile, list row, image, container, icon) is wrapped in `PressableContainer(onTap: …)`. It gives the press-scale effect, platform tap feedback, button semantics and `onLongPress`.
- Never `InkWell` / `InkResponse`, and never `GestureDetector` with `onTap`/`onLongPress`/`onDoubleTap`. A `GestureDetector` for drags and pans is fine.
- Material buttons (`FilledButton`, `OutlinedButton`, `TextButton`, `IconButton`) already have themed feedback. Don't wrap them.
- Pass `semanticLabel` when the child has no readable text. `test/architecture/pressable_taps_test.dart` enforces this rule.

## Tooltips
- Every **icon-only** tappable (back / close / other `AppCircleButton`s, bottom nav tabs, field icons like the password toggle, delete/edit icons, avatar edit badge) shows a tooltip with its localized action name.
- `PressableContainer(tooltip: …)` adds it (and uses it as the screen-reader label unless `semanticLabel` is passed). `AppCircleButton` and `FieldIcon` turn their `semanticLabel` into the tooltip; `AppBottomNavBar` uses each tab's label. Material `IconButton`s set `tooltip:`.
- Items with visible text (buttons, tiles, links, chips) need no tooltip.

## State management
- Never use `setState`. Screen and feature state lives in a Cubit/Bloc. Purely visual, widget-local state (password visibility, a tab index nothing else reads) uses `ValueNotifier` + `ValueListenableBuilder`.
- `StatefulWidget` is still allowed for owning and disposing controllers, focus nodes and animations.
- **Rebuild only what changes.** Never wrap a whole screen or form in one `BlocBuilder`. Keep the layout static and wrap each widget that reads state in its own `BlocBuilder` with a `buildWhen` on just the fields it reads (or a `BlocSelector`). Controller-driven fields need no builder.
- `test/architecture/no_set_state_test.dart` fails the build if `setState` appears in `lib/`.

## Storage
- Storage goes through the `BaseStorageService` contract (`getIt<BaseStorageService>()` / the `storageService` shortcut), like `BaseAlertService`. The implementation is `HiveStorageService`: local key-value storage is a **Hive** (`hive_ce`) box. There is no `shared_preferences`. Never depend on `HiveStorageService` directly.
- **Tokens and anything sensitive** go in `flutter_secure_storage` (`storageService.setSecureString`), never in Hive.
- Keys and folder names live in `KeyConstants`. `Hive.init` and the HydratedBloc storages are set up in `bootstrap.dart` (app-support directory).

## Offline-first (HydratedBloc cache)
- The app is offline-first, with **no local database**. Screen data is cached by **HydratedBloc**: every feature bloc/cubit extends `HydratedBloc`/`HydratedCubit`, so it restores its last state instantly on open, then refreshes from the network. The app never looks empty, even offline.
- `toJson` stores **data only** (never `apiStatus` or error messages). `fromJson` returns the data with `ApiStatus.initial`. Return `null` on bad data; the bloc then starts fresh and doesn't crash.
- Blocs for a single item (booking details …) override `id` (e.g. the booking id), so each item caches separately.
- Keep cached state small: the first page of a list, not every page loaded.
- **Always paginate.** A list whose API supports paging (`offset`/`limit`, `page`/`limit`) loads further pages on scroll (`InfiniteScrollMixin`), in the same task; never ship first-page-only. Next page from `offset = items.length`, a skeleton card while it loads, a failure keeps the list and toasts; pull to refresh resets to page one.
- UI: show the cached data whenever it exists. A full-screen loader appears only when there is no data. If a refresh fails while data is shown, keep the data and show an alert (offline / error).
- Forms, login/OTP, payment and anything sensitive are **not** cached: plain `Bloc`/`Cubit` with `// cache: off — <reason>` directly above the class.
- **Silent refresh:** when data is already on screen, refreshing (pull to refresh, returning to a screen, retry after reconnect) never clears it and never shows a full-screen loader. The data stays; it's replaced when the new response arrives; a failure shows an alert. A loader shows only when there is no data at all.
- **Tabs load once:** switching between tabs (bottom nav, segmented tabs) never refetches or rebuilds a tab from scratch. Keep tab pages alive (go_router `StatefulShellRoute` / `IndexedStack`), provide each tab's bloc above the tab so it outlives the switch, and fetch on first open only. Refetching happens only on pull to refresh (silently) or when the data is known to be stale.
- **Call the API as little as possible.** If the data is already stored locally (session, HydratedBloc cache), screens read it and never fetch just because they open, including sub-screens that show the same data (e.g. Profile → Personal Details read the stored user). Data that is already stored is not fetched at launch either: at app/dashboard start (including after a restart) fetch only what isn't stored yet. After that, fetch only on a hard refresh (pull to refresh), after the user changes it (update → save the response locally), or when it is known to be stale. One response type is stored once: responses describing the same thing (login user + profile) are merged into one local record, not cached twice.
- **No refetch after a change.** After a create, update or delete, update the data on screen from the response (a create/update returns the item → add or replace it; a delete → remove it locally) instead of calling the list/get API again. Refetch only when the response lacks the data needed.
- Logout: `AuthService.clearSession()` calls `storageService.clearUserData()` (tokens + all cached screen data). Theme/locale use a separate preferences storage and survive logout.
- `test/architecture/offline_first_test.dart` enforces the HydratedBloc / `cache: off` rule.

## Animations
- **Flutter's built-in animation APIs only.** No animation packages (`lottie` was removed as unused; re-adding it needs approval).
- Page transitions come from the theme (`pageTransitionsTheme`: Material fade-forwards on Android, native slide on iOS). Never add per-route transitions without a reason.
- Entrances: `EntranceAnimation` (fade + slight rise; `delay: AppMotion.stagger(i)` for lists). State changes: `AppAnimatedSwitcher`. Both live in `core/motion/`. Otherwise use implicit widgets (`AnimatedOpacity`, `AnimatedContainer`, `AnimatedAlign`, `AnimatedSize`, `TweenAnimationBuilder`) before writing an `AnimationController`.
- Durations and curves come from `AppMotion` only. `test/architecture/no_raw_values_test.dart` fails on raw `Duration(...)`.
- Keep animations cheap: animate opacity and transforms (no relayout), keep them short, play them once (no endless loops except loaders), and respect "reduce motion" (`MediaQuery.disableAnimationsOf`). The `core/motion` widgets already do.

## Focus nodes and controllers
- Create `FocusNode`s, `TextEditingController`s, `ScrollController`s and `PageController`s as **fields of the screen's `State`** (the screen owns them). Dispose every one in `dispose()`, then pass them down to child widgets as parameters.
- Never create one inline as an argument (`focusNode: FocusNode()`), in `build`, in a `StatelessWidget` or in a bloc.
- Shared widgets (`core/widgets`) accept `focusNode` / `controller` parameters and never create their own.
- Move focus with the passed nodes (`onFieldSubmitted: (_) => _passwordFocus.requestFocus()`). Unfocus with `context.unfocus()`.
- Scrolling a form never closes the keyboard; only a tap outside the field does (`OutsideTapUnfocus`, built into the shared fields). No `keyboardDismissBehavior: onDrag` on forms, only on search result lists.
- `test/architecture/disposables_test.dart` fails on an inline creation or a missing `.dispose()`.

## Logging
- All logging goes through `AppLogger` (`core/services/logger_service/`): `AppLogger.debug/info/warning/error(msg, tag:, error:, stackTrace:)`.
- Never use `print`, `debugPrint`, `dart:developer` `log` or `package:logger` directly. `test/architecture/no_raw_logging_test.dart` fails the build if you do.
- Never log secrets (tokens, passwords, OTPs). `LoggingInterceptor` masks them in HTTP logs.
- At startup, `ServiceLocator.logStatus()` logs one line per service (✓ ready · implementation · init time, ○ lazy, – not registered) and the total startup time (tag `Startup`). Add new core services to that report.

## Dependencies and toolchain
- **Don't add packages unless the developer asks or approves.** Prefer Flutter's built-in APIs and the packages already in `pubspec.yaml`. If a package seems necessary, propose it (why, size, alternatives) and wait.
- Use the latest package versions: `flutter pub add <pkg>`, then `flutter pub outdated --no-transitive`. Record anything held back in `docs/project/dependencies.md`.
- Android compiles and targets the highest installed SDK (currently 37). Keep AGP/Gradle versions that officially support it; don't suppress SDK warnings.
- Before using a package, read its pub.dev README (native setup) and check the API in `~/.pub-cache/hosted/pub.dev/<package>-<version>/`.

## API integration
- **Always read the API doc first.** Before integrating an endpoint, read the API doc or sample request/response the developer provides: method, URL, access/auth, body fields with required flags and limits, the description, and any response examples. Build the request model, endpoint and parsing from that, not from guesses or another endpoint. If none is provided, ask for it. Note anything the doc leaves open (no response example, unclear fields) in the reply and in `decisions.md`.
- **Parse every response field, used or not.** Models read every field the response sends into the entity (typed: numbers, bools, `DateTime` for epochs/ISO dates with `0`/`""` → null, enums where the API doc lists the values, else the raw string). Skip only exact duplicates (GeoJSON `…LocationPoint`) and Mongo's `__v`. Group large responses into sub-entities. Cached forms (`toJson`) write every field back. Use the `JsonUtils` readers.

## Small screens and large text
- Text always shows at the design size and weight, whatever the phone's font size and bold text settings: `TextSettingsLock` locks the scale at 1 (`AppFonts.minTextScale` / `maxTextScale`) and ignores bold text for the whole app. Never override either in a screen or widget.
- Bottom inset: scrolling content ends with the system inset as padding (it scrolls behind the gesture bar); never a `SafeArea` band that leaves empty white space.
- Never split a word: names use `WordFitText`; one-line labels in fixed-height controls scale down (`FittedBox(fit: BoxFit.scaleDown)`), never ellipsis-cut or clip.
- Below `AppBreakpoints.narrow`, stack side-by-side fields and collapse dense rows instead of squeezing them. Large screens keep the designed layout.
- Money is shown only through `CurrencyUtils.format` (`AppConstants.currencyDecimals` places); dates only through `DateTimeUtils.format`.

## Dialogs
- Every simple title + message dialog shows an icon badge (`icon:` on `AppDialog` / `dialogService.confirm`), like the app's other dialogs. Use an existing asset, or generate a matching one if none fits. The icon must read clearly on its badge: a bold or filled glyph, never a thin one, and a neutral badge when a gold glyph would be lost on the yellow one.

## Git
- Branches: `feature/YYYY-MM-DD-<name>`, `fix/YYYY-MM-DD-<name>`, created from the **branch currently checked out**, unless the developer names another base. Never switch to `main` first.

## Backups
- All backups (project copies, git bundles, env files) are stored in `~/Documents/backups/`, never inside `~/AndroidStudioProjects/`. If you find one there, move it to `~/Documents/backups/`.
- A full backup is a dated folder `~/Documents/backups/LuxEnroute-YYYY-MM-DD/` with both apps: a source copy without build outputs (`build/`, `.dart_tool/`, `.gradle/`, `ios/Pods/`), env files included, plus a verified `git bundle create <app>-all-branches.bundle --all`. One-off bundles and env copies go in `~/Documents/backups/LuxEnroute-misc/`.

## Daily status report (DSR)
- A DSR covers **every commit made that day on all branches** (`git log --all --since=<date>`), plus uncommitted work, never only the current branch.
- Keep it brief: the number of points asked for, one line each, grouped by feature/branch. Only work done; no pending/blocked items.

## Done check
- `flutter analyze` has no issues and `flutter test` passes.
- After env or asset changes: `dart run build_runner build --delete-conflicting-outputs`.
- KB updated (see above).
- UI changed: Appium keys added and wired, `python3 tool/generate_key_mapping.py` run (see "Appium widget keys").
