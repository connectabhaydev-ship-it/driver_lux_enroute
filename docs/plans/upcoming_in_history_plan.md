# Upcoming in History + on-trip card plan

Date: 2026-12-11 · Branch: `fix/2026-12-11-customer-driver-fixes` · Status: Done

## Goal
- The bottom nav has three tabs: History, Earnings, Settings. Upcoming Rides has no tab of its own.
- History tabs: Upcoming / Completed / Cancelled. Upcoming replaces Ongoing and is today's Upcoming Rides list (offers with Accept / Reject, accepted and live rides).
- A card for each ride under way (on the way, arrived, on trip) floats above the nav bar on every tab, as in the customer app; several rides form a carousel. A tap opens Active Ride. The LUX logo stays a plain logo.

## API
No new endpoint. Upcoming = `time=future` (for drivers it includes active rides and offers, so nothing from Ongoing is lost). The card reads the same loaded list, so it makes no request of its own.

## Structure
- `UpcomingRidesCubit` and the launch-time resume move up to `DashboardShell` (`lazy: false`), so pushes, resume and the card work on every tab.
- The Upcoming Rides branch goes; its list becomes the History tab's body, and the ride sub-routes move under `/history`.
- The selected History tab lives in the URL (`/history?tab=upcoming`, default upcoming). Ride pushes, Rate Rider and a removed ride open that link.
- `signedInHome` → `/history`.
- `OnTripCards` is copied from the customer app (`on_trip_cards.dart`) and adapted: rides = `Ride.isInProgress`, opened with `RideArgs.fromList` so steps update the list, driver status labels, no rider details.
- The shell measures the card and adds its height to the tabs' bottom inset, on top of the floating nav bar, so lists and empty states stay clear of it.
- Reused: `MeasureSize`, `RouteStops`, `AppToneBadge`. Only the two carousel tokens are copied from the customer app.

## Risks handled
- Stale Completed / Cancelled cache after a ride ends: the tab reloads silently the next time it opens.
- A cached live ride that ended while the app was closed: opening it from the card or at launch also rechecks that ride with the server; if it ended, it leaves the list.
- The customer carousel's invisible sizing copies stay in the semantics tree (read twice by a screen reader, confirmed by a test): excluded here and added to `customer-fixes.md`.

## Known limit
- Only rides in the loaded pages get a card (first 20 by pickup time).

## Decided
- Landing after login: History → Upcoming.
- Appium keys removed / renamed: approved (2026-12-11).

## KB / tests
- KB: `folder-structure.md`, `decisions.md`, `history_plan.md`, `rides_plan.md`, `dashboard_plan.md`, `customer-fixes.md`, `docs/README.md`.
- Tests: card (none, one, several, ride added / finished, tap), tab link from a push while on Completed, stale tab reload, redirect, widget keys. Regenerate the key mapping.
