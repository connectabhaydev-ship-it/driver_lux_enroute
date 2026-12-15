# Shared structure: customer and driver apps

Lux Enroute has two Flutter apps in `~/AndroidStudioProjects/LuxEnroute/`:

| App | Folder / package | ID prefix |
|---|---|---|
| Customer | `driver_lux_enroute` | `com.luxenroute.driver` |
| Driver | `driver_lux_enroute` | `com.luxenroute.driver` |

Both use the **same** structure, flavors and KB:
- Same `lib/` layout ([folder-structure.md](folder-structure.md)) and architecture rules.
- Same three flavors with the same ID scheme: `.dev` suffix for development; staging uses the production IDs (one store app per app, 2026-12-15).
- Same env mechanism, toolchain (AGP / Gradle / SDK 37) and `docs/project/rules.md` rules.
- Same `docs/` layout.

## How this app was created (2026-12-04)

Copied from `customer_lux_enroute` (all tracked files), then:
1. `customer_lux_enroute` → `driver_lux_enroute`, `com.luxenroute.customer` → `com.luxenroute.driver` (Gradle, Kotlin package folder, iOS bundle IDs, imports, docs).
2. Customer features removed (`auth`, `booking`, `dashboard`, `home`, `profile`, `trip_history`), with their widget keys, tests, test fakes and plans. `splash` kept.
3. Driver assets from the designer (icons, launcher icon, logo, earnings banner); launcher icons and native splash regenerated.
4. Customer Firebase config (`google-services.json`) not copied; the driver needs its own Firebase apps.

## Keeping them in sync

A change to shared structure or conventions in one app (new `core/` folder, shared widget, flavor change, new rule) gets mirrored in the other app by that app's own team. The driver project never edits the customer code: what the customer app needs goes in [customer-fixes.md](customer-fixes.md), which is handed to the customer team. `docs/project/rules.md` stays identical in both apps apart from the app name in its first lines. Note it in [decisions.md](decisions.md).
