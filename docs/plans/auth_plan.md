# Auth plan (driver)

Date: 2026-12-04 · Branch: `feature/2026-12-04-auth` · Status: Done (2026-12-04)

Design: `assets/design_reference/02_auth.png` (may contain mistakes; the API wins). Reuses the customer `auth` feature (`../customer_lux_enroute/lib/features/auth`, `docs/plans/auth_plan.md`, `otp_plan.md`): copy what's built, don't re-create it.

## Goal
A driver can sign up (account details → phone code → vehicle details), see "pending review", sign in once an admin activates them, reset a forgotten password, and stay signed in across launches.

## Scope
**In**
| Screen | Route | Content | Source |
|---|---|---|---|
| Welcome (Register) | `/welcome` | **Skipped for now** (no driver social login API; route kept, see `AuthRoutes.signedOutHome`). Background image, logo, tagline, Continue with email / Apple / Google, "New to LUX Enroute? Sign Up" | customer `welcome_screen` |
| Login | `/login` | Email, password, Forgot password?, **Login** button, Sign up link, Terms · Privacy | customer `login_screen` (no social row: not in the driver design) |
| Sign up | `/sign-up` | Full name, email, phone, password + "at least 8 characters" hint, terms checkbox, Create Account, Login link | customer `sign_up_screen` |
| Verify code | `/verify-otp` | Phone, 4-digit code (`OtpChannel.phone`), resend timer, Verify | customer `verify_otp_screen` |
| Forgot password | `/forgot-password` | Phone → send code | customer `forgot_password_screen` |
| Reset password | `/reset-password` | New + confirm password | customer `reset_password_screen` |
| Vehicle Details | `/vehicle-details` | Vehicle type select, vehicle make, plate number; image cards for every document the API requires (below) | **new** (sign-up step 3) |
| Sign-up completed | `/sign-up-completed` | Logo, "Sign up completed successfully", pending-review text, Back to login (→ Login) | **new** |
| Splash routing | `/splash` | Signed in → dashboard, else `AuthRoutes.signedOutHome` (Login while Welcome is skipped) | customer router redirect |

- Copy `AuthService` (session in secure storage, `clearSession()`), `AuthLocalDataSource`, the blocs (`// cache: off — credentials`) and the widgets `auth_logo`, `legal_links`, `social_sign_in_buttons`, `auth_form_layout`.
- **Sign-up flow:** Sign up → `POST /api/driver/verify` (availability) → OTP `DR` → Verify → Vehicle Details (sign-up data + `otpToken` passed as args) → pick images (`BaseFilePickerService`) → upload on Continue (`BaseFileUploadService`) → `POST /api/driver` → Sign-up completed. Register does **not** sign the driver in.
- **Forgot password:** the customer flow: phone → code `DFP` → Reset password.
- Login of a driver whose `status` isn't `active` shows the server's message (toast).
- Apple / Google buttons show "coming soon" (no driver social-login endpoint).

**Out:** Apple/Google sign-in logic, logout + delete account (settings plan), change password, dashboard.

## API (`docs/api/lux_livery.postman_collection.json`)
Existing `ApiEndpoints` names keep their names and get the driver paths; the `public` set follows.
| `ApiEndpoints` | Method + path | Request | Response |
|---|---|---|---|
| `login` | `POST /api/auth/driver/login` | email, password, deviceToken (placeholder until FCM), version | `data` = driver profile + `driverId`; parsed from the doc's fields until the developer shares a real response |
| `checkUserAvailability` | `POST /api/driver/verify` | email, mobile | message; 400 if taken |
| `otpCreate` / `otpVerify` | `POST /api/otp/create` / `verify` | mobile, type `DR` / `DFP`, otp (number, 4 digits) | `data.token` = otpToken |
| `register` | `POST /api/driver` | see below | driver (pending approval, no session) |
| `resetPassword` | `POST /api/auth/driver/password/reset/mobile` | mobile, newPassword, otpToken | message |
| `imageUpload` | `POST /api/s3upload/image-upload` (fast, unchanged) | multipart `image` | `data.url` |

Register body. **Required:** fullName, email, mobile, password, otpToken, deviceToken, vehicleMakerType, vehiclePlateNumber, and images for profilePic, drivingLicense, tcpCertificate, idCardInsurance, vehicleInspection. **Optional** (sent only when set): vehicleType (picked from the `VehicleType` enum), vehicleName, vehicleImage, vehicleRegistrationNumber, vehicleRegistrationImage, insuranceImage, the three expiry dates (`MM-DD-YYYY`), isAirportImage + airportImage (required once ticked), currentLocation, version. (Updated 2026-12-08; see `decisions.md`.)

## Structure
```
lib/features/auth/                # same layout as the customer feature
├── inject_auth.dart
├── data/  data_sources/{remote,local}, models/ (session, driver, request/*), repositories/, services/auth_service.dart
├── domain/ entities/ (session, driver, *_param incl. register_driver_param), repositories/, use_cases/
└── presentation/ auth_routes.dart, args/, bloc/ (login, sign_up, verify_otp, forgot_password, reset_password, vehicle_details), screens/, widgets/
lib/core/widget_keys/auth_widget_keys.dart
```
- `UserEntity`/`UserModel` → `DriverEntity`/`DriverModel`, parsing every profile field (vehicle + documents grouped in a `DriverVehicleEntity`).
- `OtpPurpose` values switch to driver codes: `signUp('DR')`, `updateUser('DU')`, `resetPassword('DFP')`.
- A driver document enum (`DriverDocument`, `core/enums/`) lists the image cards, with labels in its own file, so one card widget is built from a list.
- Vehicle Details stays in `auth` for now. The image card becomes a core widget (`AppImageUploadTile` in `core/widgets/`) because Settings → Vehicle Details reuses it.

## Impact
- Router: auth routes + splash redirect (`TODO(auth)` removed); `TODO(dashboard)` placeholder stays.
- DI: `injectAuth()` registers `BaseAuthService`; Bearer + 401 handling start working.
- Core: `ApiEndpoints` paths, `OtpPurpose` codes, `DriverDocument` enum, new `AppImageUploadTile`. Customer follow-up in `decisions.md`: the upload tile.
- ARB: copy the customer auth strings that exist only in its feature, plus new ones (vehicle details, document labels, sign-up completed, vehicle type labels in `VehicleTypeX`).
- Widget keys: `auth_*` keys copied from the customer app (marked `| added 2026-12-04`), plus `auth_vehicleDetails_*` and `auth_signUpCompleted_*`; regenerate the mapping.

## KB updates
`folder-structure.md` (auth feature), `components.md` (upload tile), `decisions.md` (driver endpoints, OTP codes, document cards, customer follow-ups), `README.md` status, `driver_app_plan.md` (auth ticked, vehicle sign-up step folded into auth).

## Test plan
- Copy and adapt the customer tests `auth_data_test`, `auth_blocs_test`, `auth_widget_keys_test`, and the `auth_test_harness` / `fake_auth_service` support files.
- Add: register request JSON, driver model parsing, the vehicle details bloc (upload + register, upload failure), and splash redirect.
- `flutter analyze` + `flutter test` (architecture tests included).

## Decisions (developer, 2026-12-04)
1. Register fields missing from the design: add image cards (and a make field) for everything the API requires.
2. Verification is by phone (4-digit SMS code), not email.
3. Forgot password works like the customer app (phone → code → reset).
4. Apple / Google: "coming soon" for now.
5. Login response: the developer shares a real response after integration; the model is updated then.
6. Upload: keep the fast `image-upload` endpoint.
7. Fix the design's button/hint texts: Login button reads "Login", plate field gets a plate-number hint.
