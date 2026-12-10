# Driver location plan

Date: 2026-12-09 · Branch: `feature/2026-12-09-active-ride` · Status: Approved (developer, 2026-12-09)

## Goal
Dispatch and the rider see where the driver is: the app publishes the driver's position over MQTT while signed in, also in the background.

## Scope
- In: `lux/{env}/driverLocation/{driverId}` every 4 s on a ride / 20 s idle while signed in (payload: see decisions 2026-12-10) (QoS 0, retained); an empty retained message on sign-out; `PUT /api/driver` `currentLocation` as the fallback when the publish fails (at most every 60 s); background location (Android foreground service with a notification, iOS `location` background mode); reconnect after a Wi-Fi ↔ mobile switch (debounced 1 s).
- Out: an on-duty toggle (no API), the `booking` topic (customer only), `lux/error`.

## Structure
- `core/services/realtime_service/driver_location_publisher.dart`, started and stopped by `RealtimeConnectionManager` (stopped before the disconnect so the clear reaches the broker).
- `BaseRealtimeService.clearRetained`, `BaseLocationService.setBackgroundMode`, `InternetService.onNetworkChanged`.

## Open
- Notification small icon: the plugin's default until one is provided (`TODO(icon)`).
- Backend: retained/empty location handling isn't deployed yet (guide).
