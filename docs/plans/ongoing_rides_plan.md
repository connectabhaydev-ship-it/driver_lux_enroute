# Ongoing Rides plan

Date: 2026-12-15 · Branch: `feature/2026-12-15-ongoing-rides` · Status: Done

- **Goal:** a page with only the rides under way (on the way, arrived, on trip). Tapping the LUX logo in the bottom nav pushes it over the dashboard (`/history/ongoing`); the tabs don't change. No design: cards as on Upcoming.
- **API:** `GET /api/booking?time=present`, by pickup time, paged.
- **Files:** `OngoingRidesCubit`, `OngoingRidesScreen`, `RidesUseCase.getOngoing`; reuses `RideListView` and `UpcomingRideCard`. Card → Active Ride, link → Ride Details.
- **In step:** the route's `extra` is the dashboard's `UpcomingRidesCubit`; steps and cancels go to both lists (`RideArgs.fromList(alsoIn:)`), pushes to each.
- **Upcoming tab:** hides rides under way (`RideListState.upcoming`, display only).
- **Launch** (`ActiveRideResumer`): one ride under way, or the one on trip → Active Ride; several with none on trip → this page. Opens after the dashboard's permission dialogs are answered.
