# Earnings plan

Date: 2026-12-08 · Branch: `feature/2026-12-08-earnings-and-apis` · Status: Integrated (models provisional)

- **Goal:** Earnings tab: black "Total Earnings" banner (the latest week's driver total) and Latest Transactions (that week's rides: route, pickup time, status, `driverAmount`).
- **API:** `GET /api/driver/payment/weekly/summary` (`ApiEndpoints.driverWeeklySummary`), then `GET …/weekly/details?weekString=` (`driverWeeklyDetails`) for the first (latest) week. No weeks → $0 + empty state, no second call.
- **Week picker:** app bar "Filter" action (icon pending) opens `EarningsFilterSheet`: every week as a chip with its payout status. A draft until "Show earnings"; "Latest week" goes back at once. Each week fetched once; refresh keeps an older selected week.
- **Banner:** total, "Weekly Earnings", then the selected week's dates and payout status (tap opens the week picker).
- **Title:** "Latest Transactions" only on the latest week with rides.
- **Files:** `features/earnings/{data,domain,presentation}` + `inject_earnings.dart`; `EarningsCubit` (HydratedCubit: fetched without cache, on pull to refresh, and after a ride ended via `StaleEarningsCubit`); shared `core/widgets/app_section_card.dart`; `DriverPayoutStatus` enum; `BookingStatus.tripStatus`.
- **Open:** response models are provisional until real responses are in (see `decisions.md`); empty state and card tap not designed; no week picker.
