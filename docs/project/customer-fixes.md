# Customer app: changes needed

Issues found in `customer_lux_enroute` while building the driver app. The driver project never edits the customer code; this list is handed to the customer team, who fix it there.

## Open

| # | Found | What | Where (customer) | Fix / driver reference | Status |
|---|---|---|---|---|---|
| 1 | 2026-12-12 | Profile photo shows a placeholder for seconds on first open after launch | `features/dashboard` (Profile header photo) | Warm it on dashboard open with `UiUtils.precacheNetworkImage(url)`. Ref: driver `ui_utils.dart`, `dashboard_shell.dart` | open |
| 2 | 2026-12-12 | No loader for a single value; `LoadingDots`, `AppOpacity.opaque`, `AppStrings.loadingDot` exist only here | `core/motion`, tokens, constants | Copy `core/motion/loading_dots.dart` (and the two values) when a value needs a loading state. Ref: driver `loading_dots.dart` | open |
