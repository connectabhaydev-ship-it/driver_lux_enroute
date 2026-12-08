# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

Each item: **what** is wrong, **where** (file / feature), the **fix** (with the driver file that already does it, if any). Status is `open` until the customer team confirms it is done; then mark it `done YYYY-MM-DD`.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-08 | System bars aren't edge to edge; `SystemUiOverlayStyle.light/dark` paints the Android nav bar black. Required: the system navigation bar stays **transparent** on every screen (and under sheets/dialogs), content draws behind it, and only the icon brightness changes | `lib/app/bootstrap.dart`, screens that set the system UI style | Add `AppSystemUi` (`apply()` at startup, `light`/`dark` per screen, both with a transparent nav bar and contrast enforcement off); never use `SystemUiOverlayStyle.light/dark` directly; driver: `lib/core/design_system/theme/app_system_ui.dart` + `bootstrap.dart` | open |
| 2 | 2026-12-04 | Auth routes cast `state.extra!` without a guard (crash on a missing extra) | `lib/core/services/navigation_service/router.dart` (auth routes) | Use `requireExtra` → Welcome, as the driver auth routes do | open |
| 3 | 2026-12-04 | A stored session of the wrong shape throws a `TypeError` at startup | auth local data source / `readSession` | Check the shape; read a bad session as signed out (driver `readSession`) | open |
| 4 | 2026-12-04 | `GeoPoint.toJson` writes `latitude`/`longitude`, but `fromLatLng` reads `lat`/`lng`, so it doesn't round-trip | `lib/core/services/location_service/geo_point.dart` and models that cache a `GeoPoint` | Write `{lat, lng}` where the model is read back with `fromLatLng` (driver `DriverModel`) | open |
| 5 | 2026-12-04 | A repeated identical resend-code error doesn't toast again, and an empty error can toast | auth OTP / resend bloc and its listener | Clear the message in state before emitting; skip empty messages (driver auth bloc) | open |
| 6 | 2026-12-04 | `NotificationNavigator` depends on `BaseAuthService`, so it fails before auth is registered | `lib/core/services/` notification navigator | Take `bool Function() isSignedIn` instead (driver version) | open |
| 7 | 2026-12-04 | Rule missing: "Designs may contain mistakes (the API doc and the rules win)" | `docs/project/rules.md` | Copy the rule from the driver `rules.md` | open |
| 8 | 2026-12-04 | No image-upload tile for document photos (only if the customer needs one) | `lib/core/widgets/`, `AppSizes` | Optional: `AppImageUploadTile` + `uploadDash` / `imageUploadTile*` tokens from the driver app | open |
| 9 | 2026-12-08 | `AppAvatar` edit badge renders the icon with `Assets.svgs.profileImageEdit.svg()` (bypasses `UniversalImage`) | `lib/core/widgets/avatar/app_avatar.dart` | Use `AvatarEditBadge` (`UniversalImage`) from the driver app | open |
| 10 | 2026-12-08 | `VehicleOptionModel.fromJson` casts `json['vehicleType'] as String?` (throws on a non-string value) and reads `id` / `name` by string interpolation instead of the `JsonUtils` readers | `lib/features/booking/data/models/vehicle_option_model.dart` | Use the `JsonUtils` readers (`toText`); driver: `lib/features/auth/data/models/vehicle_category_model.dart` | open |
| 11 | 2026-12-08 | Rule changed: designs are a visual reference only; a screen backed by an API includes every field the API offers (required/optional as the API doc says) | `docs/project/rules.md` | Copy "Designs are a visual reference, not the full spec" from the driver `rules.md` | open |
| 12 | 2026-12-08 | `context.unfocus()` calls `FocusScope.of(this).unfocus()`: the route scope keeps its last focused field and refocuses it (keyboard pops up) when a sheet, dialog or date picker above it closes | `lib/core/extensions/context_extensions.dart` | Use `FocusManager.instance.primaryFocus?.unfocus()` (driver `FocusContextX`) | open |
| 13 | 2026-12-08 | Rule added: rebuild only what changes. `home_screen`, `choose_vehicle_screen`, `ride_summary_screen` wrap the whole body in one `BlocBuilder`, and most other screens' builders have no `buildWhen` (auth, trip history, booking, profile) | `docs/project/rules.md`, `lib/features/**/screens/` | Copy "Rebuild only what changes" from the driver `rules.md`; split body builders per widget and add `buildWhen` on the fields read (driver: `vehicle_details_screen.dart`) | open |
| 14 | 2026-12-08 | `AppScaffold` can't centre a scrollable body vertically (the scroll view gives the body unbounded height) | `lib/core/widgets/app_scaffold.dart` | Optional: add the `centered` parameter from the driver `AppScaffold` | open |
| 15 | 2026-12-08 | Network images aren't cached on disk: `UniversalImage` uses `Image.network` (memory only), so the profile photo downloads on every launch and is blank offline. Rule added: cache network images | `lib/core/widgets/universal_image.dart`, `pubspec.yaml`, `docs/project/rules.md` | Add `cached_network_image`; render raster URLs with `CachedNetworkImage` (driver `UniversalImage._cachedNetwork`); copy "Network images are cached on disk" from the driver `rules.md` | open |
| 16 | 2026-12-08 | Screens with an app bar start their content flush under it (no top gap): `AppScaffold` pads the body only horizontally (`AppSpacing.screen`) | `lib/core/widgets/app_scaffold.dart` | Pad the body with `AppSpacing.screenWithVertical` (top + bottom `md`); driver `AppScaffold` | open |
| 17 | 2026-12-08 | The currency isn't set from one place: `CurrencyUtils.format` requires `currencyCode`, so every caller passes `AppConstants.currencyCode` itself | `lib/core/utils/currency_utils.dart` and its callers | Default `currencyCode` to `AppConstants.currencyCode` and drop it from callers (pass one only when the API sends it, e.g. `TripEntity.currencyCode`); driver `CurrencyUtils` | open |
| 18 | 2026-12-08 | `AppChip` sets `alignment: Alignment.center` on its container, so in a `Wrap` or `Column` it fills the offered width instead of sizing to its label (fine only in a horizontal scroll row) | `lib/core/widgets/chips/app_chip.dart` | Drop `alignment` and centre the label with `Center(widthFactor: 1, …)`, `maxLines: 1`; driver `AppChip` | open |

## Done

None yet.
