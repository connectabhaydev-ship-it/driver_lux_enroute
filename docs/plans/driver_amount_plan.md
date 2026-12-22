# Driver amount plan

Date: 2026-12-22 · Branch: `feature/2026-12-22-driver-amount` · Status: Done

## Goal
The driver sees only their own amount (`driverAmount`), never the rider's fare or its breakdown.

## Changes
- `Ride` entity: replace the `fareTotal` getter (breakdown total, else estimate) with a `driverEarning` getter (`driverAmount`, null when missing). Parsing stays as is: `fareBreakdown`, `estimatedFareBreakdown`, `payableAmount…` are still read and cached (API rule), just not shown.
- `RideVehicleRow` amount (Ride Details / Active Ride via `RideOverviewCard`, ride offer dialog): show `driverEarning` instead of `fareTotal`.
- Ride offer dialog and Ride Request: remove the "Your earning" row (no amount before completion).
- Ride Details: remove the "Fare Breakdown" section. `RideFareBreakdown` is no longer used, so delete it along with its now-unused ARB keys (`kFareBreakdown`, `kSubtotal`, `kTotalPaid` if unused elsewhere).
- History card: amount = `driverEarning` (skeleton placeholder uses `driverAmount: 0`).
- Earnings: already uses `driverAmount`, no change.
- Tests: update `rides_widget_keys_test`, `ride_offer_test`, the history tests; KB: `decisions.md` entry, `components.md` if it lists `RideFareBreakdown`.

## Widget keys
- Remove: `rides_rideDetails_fareRow_<key>`, `rides_rideDetails_fareSubtotalRow`, `rides_rideDetails_fareTotalRow`.
- Keep: vehicle-row keys and `history_history_amountText_<id>` (doc line reworded to "driver amount").

## Decisions (2026-12-22)
- Only `driverAmount`, and only on completed rides (the API sets it once the ride is done): History Completed tab, its Ride Details, Earnings.
- No amount on offers, upcoming, active, cancelled or rejected rides; the offer / Ride Request "Your earning" rows are removed (`kYourEarning` dropped).
- Tip: no tip feature for now; `tipForDriver` is parsed, never shown or added.
- Keys removed (`// removed 2026-12-22` lines): `rides_rideDetails_fareRow_<key>`, `rides_rideDetails_fareSubtotalRow`, `rides_rideDetails_fareTotalRow`, `rides_rideRequest_earningRow`, `rides_rideOffer_earningRow`.
