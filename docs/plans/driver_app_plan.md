# Driver app plan

Date: 2026-12-04 · Status: Draft (each feature gets its own `<feature>_plan.md`, approved before it's built)

## Goal
Build the driver screens from the design (screenshots in `assets/design_reference/`, not bundled). Reuse the customer app's code where a screen matches; the API is the driver half of `docs/api/lux_livery.postman_collection.json`.

## Screens (all TODO)
- [x] **Splash**: done (signed out → Welcome; signed in → dashboard Upcoming Rides).
- [x] **auth** (`plans/auth_plan.md`, done 2026-12-04; verification by phone, not email): Register/Welcome (email, Apple, Google), Login, Sign up (name, email, phone, password, terms), Verify email (6-digit code, resend), Forgot password, Sign-up completed ("pending review", Go Home). API: Driver login, Register driver, Check email/mobile, Send/Verify OTP, Driver reset password. Close to the customer `auth` feature.
- [x] **vehicle** (sign-up step, folded into `auth` with an image card for every required document): Vehicle Details form (vehicle type select, driving licence / registration / insurance image uploads, plate number, Continue). API: Vehicle list, file upload, Register driver.
- [x] **dashboard** (`plans/dashboard_plan.md`, shell done 2026-12-08): floating bottom nav shell (LUX logo, then Rides, Earnings, History, Settings tabs), driver-styled `AppBottomNavBar`. Tab screens are empty until their designs.
- [ ] **ride_request**: Pick & Drop Ride (map, pickup / drop-off, note, kids booster seat, Accept / Cancel). API: Accept / reject / cancel assignment.
- [ ] **rides**: Upcoming Rides list (route card, date, Cancel). API: Booking list.
- [x] **earnings** (`plans/earnings_plan.md`, integrated 2026-12-08; response models provisional): latest week's total + its rides. API: Driver Payments weekly summary → details.
- [ ] **history**: Ongoing / Completed / Cancelled tabs (`AppSegmentedControl`), route card + price + status. API: Booking list.
- [ ] **settings**: Settings header (avatar, name, email), menu (Driver Details, Vehicle Details, Disclaimer, Terms and Conditions, Delete Account, Logout), Delete Account and Logout dialogs. Driver Details view/edit (UI done 2026-12-08, ported from the customer `PersonalDetailsScreen`; save TODO) and Vehicle Details view/edit (replace document images). API: Get / Update driver profile, Delete my account, Logout.

## Open
- Icons still missing from the provided assets: bottom nav tab icons (rides, history), Disclaimer icon, the camera badge style. They get `// TODO(icon)` until provided.
- Driver Firebase apps (Android + iOS, per flavor).
- Driver push types and their destinations (`resolveNotificationRoute`).
