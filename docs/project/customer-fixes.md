# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

Each item: **what** is wrong, **where** (file / feature), the **fix** (with the driver file that already does it, if any). Status is `open` until the customer team confirms it is done; then mark it `done YYYY-MM-DD`.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-08 | System bars aren't edge to edge; `SystemUiOverlayStyle.light/dark` paints the Android nav bar black | `lib/app/bootstrap.dart`, screens that set the system UI style | Add `AppSystemUi` (`apply()` at startup, `light`/`dark` per screen); driver: `lib/core/design_system/` + `bootstrap.dart` | open |
| 2 | 2026-12-04 | Auth routes cast `state.extra!` without a guard (crash on a missing extra) | `lib/core/services/navigation_service/router.dart` (auth routes) | Use `requireExtra` → Welcome, as the driver auth routes do | open |
| 3 | 2026-12-04 | A stored session of the wrong shape throws a `TypeError` at startup | auth local data source / `readSession` | Check the shape; read a bad session as signed out (driver `readSession`) | open |
| 4 | 2026-12-04 | `GeoPoint.toJson` writes `latitude`/`longitude`, but `fromLatLng` reads `lat`/`lng`, so it doesn't round-trip | `lib/core/services/location_service/geo_point.dart` and models that cache a `GeoPoint` | Write `{lat, lng}` where the model is read back with `fromLatLng` (driver `DriverModel`) | open |
| 5 | 2026-12-04 | A repeated identical resend-code error doesn't toast again, and an empty error can toast | auth OTP / resend bloc and its listener | Clear the message in state before emitting; skip empty messages (driver auth bloc) | open |
| 6 | 2026-12-04 | `NotificationNavigator` depends on `BaseAuthService`, so it fails before auth is registered | `lib/core/services/` notification navigator | Take `bool Function() isSignedIn` instead (driver version) | open |
| 7 | 2026-12-04 | Rule missing: "Designs may contain mistakes (the API doc and the rules win)" | `docs/project/rules.md` | Copy the rule from the driver `rules.md` | open |
| 8 | 2026-12-04 | No image-upload tile for document photos (only if the customer needs one) | `lib/core/widgets/`, `AppSizes` | Optional: `AppImageUploadTile` + `uploadDash` / `imageUploadTile*` tokens from the driver app | open |

## Done

None yet.
