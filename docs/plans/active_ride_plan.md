# Active ride plan

Date: 2026-12-09 · Branch: `feature/2026-12-09-active-ride` · Status: Integrated

## Goal
The driver takes an accepted ride through its steps on one map screen: Enroute → Arrived → Start Ride → Complete Ride. Then the driver rates the rider.

## Scope
- **In:**
  - `ActiveRideScreen`: map plus a sheet.
  - `RateRiderScreen`.
  - Entry from Ride Details and from the Upcoming card.
  - Resume of an active ride on launch.
  - Call the rider.
  - GPS trail for `completed`.
- **Out:** MQTT (live location / rider updates, added last behind its own data source) and chat (`// TODO(chat)`).

## API
- `PUT /api/booking/ride/current/status` → `rideCurrentStatus`.
  - Body: `bookingId` and `status` (`enRoute` | `arrived` | `onTrip` | `completed`), plus `coordinates` `[[lat,lng],…]` on `completed`.
  - Answers `data.booking` (confirmed on a real ride).
- `POST /api/rating/driver` → `rateRider`. Body: `bookingId`, `rating` 0–5, optional `remarks`; Skip sends `isRatingSkippedByDriver: true`.
- Cancel reuses `PUT /api/booking/driver/assignment/status` `cancel`. The link is hidden once the ride is `onTrip`, because the API refuses it then.

## Screens
- **Active ride:**
  - The map shows the driver's location (`location`) and a route (`BaseMapsService.route`): to the pickup up to `arrived`, to the drop-off on `onTrip`.
  - The sheet shows the title (ride type), the rider tile with chat / call, Booking ID + Booked On, pickup time, pickup + drop-off, and the step button.
  - Cancel shows while the ride is not yet `onTrip`.
  - The step button label comes from a `BookingStatus` extension (`nextStep`, `actionLabel`).
  - Enroute waits for the start window; Enroute and Start Ride need location and notifications on (`ensureForRide`).
- **Rate rider** (from the customer-style Review design):
  - Back and Skip.
  - The "Your ride is complete!" card with Booked On and 5 stars.
  - The rider tile, the remarks field and Submit.
  - Design slips fixed: no tip (the driver API has none) and "…to Rider". The rating-question chips are not shown, since the driver API takes no `customQuestions`.
  - After Submit or Skip, the app goes back to Upcoming and the ride leaves the list.

## Structure
- `features/rides`: `RideProgressCubit` (HydratedCubit, `id` = ride id) and `RateRiderCubit` (`// cache: off — form`), with use cases, repository and data-source methods.
- Routes `/history/active` and `/history/rate`.
- GPS trail: `RideTrackingCubit` (HydratedCubit per ride) records from `onTrip`, so a restart doesn't lose the points; cleared after `completed`. Complete Ride asks for confirmation.
- Upcoming list is updated through the `RideArgs` callback, with no refetch.

## Open
- The `onTrip` step has no design. Button "Complete Ride", same sheet.
- Call uses `tel:` with the rider's `mobile` (shown only once the ride is accepted).
- How the backend should treat a launch-time resume when several rides are active (assume the earliest).

## KB / tests
- KB: `folder-structure.md`, `decisions.md`, `rides_plan.md` link, README status.
- Tests:
  - cubit tests (step order, local update, failure keeps state);
  - widget-key test;
  - trail (tracking cubit) test.
- Regenerate the key mapping.
