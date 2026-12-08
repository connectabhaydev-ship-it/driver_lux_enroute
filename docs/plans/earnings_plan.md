# Earnings plan

Date: 2026-12-08 · Branch: `feature/2026-12-08-earnings-and-apis` · Status: Integrated (models provisional)

- **Goal:** Earnings tab: black "Total Earnings" banner (the latest week's driver total) and Latest Transactions (that week's rides: route, pickup time, status, `driverAmount`).
- **API:** `GET /api/driver/payment/weekly/summary` (`ApiEndpoints.driverWeeklySummary`), then `GET …/weekly/details?weekString=` (`driverWeeklyDetails`) for the first (latest) week. No weeks → $0 + empty state, no second call.
- **Filters:** app bar "Filter" action (icon pending) opens `EarningsFilterSheet`: status (All / Pending / Paid → `status` query on both calls) and week chips (the summary's `weekString`s → weekly details). Picks are a draft until "Apply filters" (a picked status preloads its weeks); "Clear filters" resets to All + latest week at once. Each status and week fetched once; refresh keeps the selected week.
- **Title:** "Latest Transactions" only on the latest week with rides.
- **Files:** `features/earnings/{data,domain,presentation}` + `inject_earnings.dart`; `EarningsCubit` (HydratedCubit: fetched only without cache, then pull to refresh); shared `core/widgets/app_section_card.dart`; `DriverPayoutStatus` enum; `BookingStatus.tripStatus`.
- **Open:** response models are provisional until real responses are in (see `decisions.md`); empty state and card tap not designed; no week picker.
