# Lux Enroute Driver App — Knowledge Base

Last updated: 2026-12-21

The KB for `driver_lux_enroute`, the driver app for Lux Enroute. It was created from the customer app (`customer_lux_enroute`) on 2026-12-04 and uses **the same structure, flavors and KB layout**; see [project/shared-structure.md](project/shared-structure.md).

Keep this KB current: every change that touches structure, flavors, env keys, dependencies or conventions updates the matching doc **in the same commit** (rule in `docs/project/rules.md`).

## Index

| Doc | What it covers |
|---|---|
| [project/setup.md](project/setup.md) | Toolchain, first run, everyday commands |
| [project/folder-structure.md](project/folder-structure.md) | Root, `lib/`, `core/` and feature layout |
| [project/environments.md](project/environments.md) | Flavors, bundle IDs, env files, Android/iOS wiring, adding a key |
| [architecture/clean-architecture.md](architecture/clean-architecture.md) | Layers, data flow, code patterns, naming, new-feature checklist |
| [project/dependencies.md](project/dependencies.md) | Packages and versions, toolchain versions |
| [project/shared-structure.md](project/shared-structure.md) | How this app and the customer app stay in sync |
| [project/components.md](project/components.md) | Catalog of shared UI components (check before building UI) |
| [project/widget-keys.md](project/widget-keys.md) | Appium widget keys: naming, file format, mapping generator |
| [project/customer-fixes.md](project/customer-fixes.md) | Customer app issues found here, handed to the customer team to fix (never fixed from this project) |
| [project/manual-todo.md](project/manual-todo.md) | Manual setup steps the developer still has to do (Firebase, keys, signing, icons …) |
| [project/decisions.md](project/decisions.md) | Decision log (why things are the way they are) |
| [api/lux_livery.postman_collection.json](api/lux_livery.postman_collection.json) | Backend API reference (Postman, with docs per request): import into Postman and set `baseUrl` |
| [plans/driver_app_plan.md](plans/driver_app_plan.md) | Driver screens from the design and their TODO status |
| [plans/](plans/) | Feature plans (`<feature>_plan.md`), written before implementation |
| [templates/plan-template.md](templates/plan-template.md) | Template for a feature plan |

## Status

| Area | State |
|---|---|
| Project + 3 flavors (Android + iOS), IDs `com.luxenroute.driver(.dev)`, iOS store app `com.luxdc.ios`; staging uses the production IDs | Done — same as the customer app |
| Folder structure, `core/` (tokens, theme, widgets, network, services, motion, enums, l10n) | Done — same as the customer app |
| Rules + architecture tests (`test/architecture/`) | Done — same as the customer app |
| App update check (launch, optional / forced prompt; shared with customer) | Done — needs `APP_STORE_ID` per flavor for iOS |
| In-app web pages (static pages API) + full-screen image viewer | Done — URL from `GET /api/v1/webview?status=`; opened from Login (Terms, Privacy) and Settings (all six pages) |
| Appium widget keys | Done — `common_` + splash keyed; every new UI adds keys |
| Launcher icons / native splash | Done — driver icon (`assets/ic_launcher/`), logo on black |
| Splash | Done (signed out → Welcome; signed in → dashboard) |
| Auth (Welcome, Login, Sign up, Verify code, Vehicle Details, Sign-up completed, Forgot / Reset password) | Done (Welcome background photo pending) |
| Dashboard shell + floating bottom nav + ride card | Done (History, Earnings, Settings) |
| Driver features | Upcoming rides (in History), ongoing rides (LUX logo), ride request, active ride (Enroute → Complete Ride) + rate rider, earnings, history, settings integrated, chat and live driver location over MQTT (broker values pending), live tracking on Active Ride (gliding car, shrinking route, one route call per leg) — see [plans/driver_app_plan.md](plans/driver_app_plan.md) |
| Dark theme | Pending — needs a dark palette from design |
| Firebase / push notifications | FCM done (Android + iOS, all flavors; staging uses the production files); iOS Push capability done; APNs key for the driver iOS app to confirm |
| Release signing (Android) | Pending — release still uses the debug key |
