# Live tracking plan (driver)

Date: 2026-12-10 · Branch: `feature/2026-12-10-live-tracking` · Status: Done (mirror of the customer app's plan, commit 8264062)

## Goal
On Active Ride the driver's own car glides between GPS fixes. The route line shrinks behind it, and the route API is called once per leg.

## Scope
- Shared core, same as the customer app: `GeoUtils`, `RouteProgress`, `TrackingConstants`, `RouteLeg` + `TripStatus.routeLeg`, `AppMap` glide (`rotation`, `motion`, ~10 FPS, no camera move for the car).
- `RideRouteCubit`: one leg at a time, cached per ride (normal / pick & drop: driver → pickup, then pickup → drop-off from `arrived`; hourly: driver → pickup only). `track(ride)` on ride changes, `progress(fix)` on each accepted fix. A drawn route is never fetched again, also off the route (since 2026-12-15, billing). The line to the pickup goes once the driver is within 100 m of it, also by another road.
- The car comes from the driver's own `BaseLocationService.fixes`, filtered by `LocationFixFilter`. MQTT is never read for it.
- Car image: `assets/images/driver_marker.png` (top-down, facing north), turned to the fix's heading.

## Test plan
`GeoUtils`, `RouteProgress`, `RideRouteCubit`, `LocationFixFilter`, `AppMap` widget test (camera, ticker, ~10 FPS), and publisher `0,0`.
