# Notifications plan

Date: 2026-12-09 · Branch: `feature/2026-12-09-active-ride` · Status: Done

## Goal
The driver's six pushes keep the app in step: new offers appear, cancelled or reassigned rides leave, and hour or destination changes update the open ride. A tap opens Upcoming Rides (or the chat).

## Scope
- **In:**
  - Driver push types and fields.
  - `RideUpdatesRepository`: a push → `GET /api/booking?bookingId=` (change) or a local removal (cancel / reassign).
  - Upcoming list, Ride Request / Details / Active Ride kept live; the route redraws on a new drop-off.
  - Token refresh → `PUT /api/driver {deviceToken}`.
  - Notification permission asked on the dashboard.
- **Out:**
  - Push on/off toggle (`receiveFcms`): no design → `TODO(settings)`.
  - In-app notification list: the API has none for drivers.

## API
- `GET /api/booking?bookingId=` → `ApiEndpoints.bookings` (one booking, same list shape).
- `PUT /api/driver` → `ApiEndpoints.updateProfile` with `deviceToken`.
