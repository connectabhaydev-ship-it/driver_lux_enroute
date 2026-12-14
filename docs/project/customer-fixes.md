# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-12 | Profile photo shows a placeholder for seconds on first open after launch | `features/dashboard` (Profile header photo) | Warm it on dashboard open with `UiUtils.precacheNetworkImage(url)`. Ref: driver `ui_utils.dart`, `dashboard_shell.dart` | done 2026-12-14 |
| 2 | 2026-12-12 | No loader for a single value; `LoadingDots`, `AppOpacity.opaque`, `AppStrings.loadingDot` exist only here | `core/motion`, tokens, constants | Copy `core/motion/loading_dots.dart` (and the two values) when a value needs a loading state. Ref: driver `loading_dots.dart` | open |
| 3 | 2026-12-14 | Assigned, on the way, arrived and on trip statuses all show the same gray (`info` falls back to gray; there is no blue in the stylesheet) | `core/enums/trip_status.dart` (`TripStatusX.tone`) | Palette only: assigned `neutral`, on the way / arrived `inverse` (black), on trip `success`. Ref: driver `trip_status.dart` | done 2026-12-14 |
| 4 | 2026-12-14 | Trip time/distance: an actual `timeTaken` / `milesCovered` of `0` (sent until the ride ends) wins over the estimate, so the line hides or shows 0; distance is always converted to km, no unit choice | `features/trip_history/data/models/trip_model.dart` (`?? estimate`, `kmPerMile`), `core/constants/app_constants.dart` | Use the actual value only when above 0, else `estimatedTimeTaken` / `estimatedMilesCovered`. Show the API's miles (`2.32 mi`, pattern `#,##0.##`) through `AppConstants.distanceUnit` + `DistanceUnit` (`fromMiles`, `label(l10n)`); ARB `kTripDurationDistance` gets a `{unit}` placeholder, plus `kDistanceUnitMiles` / `kDistanceUnitKilometres`. Ref: driver `ride.dart` (`tripMinutes`, `tripMiles`), `distance_unit.dart`, `ride_vehicle_row.dart` | done 2026-12-14 |
| 5 | 2026-12-14 | A disabled `AppTextLink` (`onTap: null`) keeps its full colour, so it looks tappable while an opposite action is being sent | `core/widgets/links/app_text_link.dart` | Wrap in `Opacity(AppOpacity.disabledContent)` when `onTap` is null, like `AppButton`; disable the opposite action while one is sending (start ↔ cancel). Ref: driver `app_text_link.dart`, `cancel_ride_link.dart` | open |
