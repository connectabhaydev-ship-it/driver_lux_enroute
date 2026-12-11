# History plan

Date: 2026-12-09 · Branch: `feature/2026-12-09-upcoming-rides` · Status: Integrated

- **Goal:** History tab (`/history`): Upcoming / Completed / Cancelled (`TripHistoryTab`, `AppSegmentedControl`), ride cards on `RideSummaryCard` (route, time, status on Completed/Cancelled, driver's amount). `GET /api/booking`: upcoming `time=future` (the `UpcomingRidesList` of `rides`, see [upcoming_in_history_plan.md](upcoming_in_history_plan.md)), completed `status=completed`, cancelled `status=cancelled` (no `time`: `time=past` overrides `status` on the server). Paged and cached per tab (`HistoryRidesCubit` on the shared `RideListCubit` / `RideListView`).
- **Open:** amount for rides without `driverAmount`; `rescheduled` rides are not in Cancelled (the `status` filter has no "cancelled or rescheduled").
