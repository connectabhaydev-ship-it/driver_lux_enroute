# History plan

Date: 2026-12-09 · Branch: `feature/2026-12-09-upcoming-rides` · Status: Integrated

- **Goal:** History tab (`/history`): Ongoing / Completed / Cancelled (`TripHistoryTab`, `AppSegmentedControl`), ride cards on `RideSummaryCard` (route, time, status on Completed/Cancelled, driver's amount). `GET /api/booking`: ongoing `time=present`, completed `status=completed`, cancelled `status=cancelled` (no `time`: `time=past` overrides `status` on the server). Paged and cached per tab (`HistoryRidesCubit` on the shared `RideListCubit` / `RideListView`).
- **Open:** card tap (no design; Ride Details is nested under Upcoming Rides); amount for rides without `driverAmount`; `rescheduled` rides are not in Cancelled (the `status` filter has no "cancelled or rescheduled").
