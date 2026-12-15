# Manual setup TODO (developer)

Last updated: 2026-12-04

Setup steps that can't be done from the code. Tick each one when it's done.

- [ ] **Firebase:** development is done (Android + iOS). Create driver apps for staging and production (`com.luxenroute.driver.staging`, and the production IDs in the Gradle / Xcode projects). Add `google-services.json` to `android/app/src/<flavor>/` and `GoogleService-Info.plist` to `ios/config/<flavor>/`. Confirm an APNs key is uploaded for each driver iOS app (Project settings → Cloud Messaging).
- [ ] **Google Maps keys:** if the keys are restricted to the customer app's package/bundle ID, add the driver IDs (and the Android SHA-1s) in Google Cloud, or make separate keys. Put them in `env/.env.<flavor>`.
- [ ] **Env files:** Check the other values are right for the driver.
- [ ] **Google and Apple sign-in:** create Google OAuth clients for the driver IDs and turn on the Sign in with Apple capability for the new bundle IDs.
- [ ] **iOS signing:** choose the Team in Xcode and register the three driver bundle IDs and their provisioning profiles.
- [ ] **App Store ID:** set `APP_STORE_ID` in each `env/.env.<flavor>` once the driver app is on the App Store (iOS "Update Now" link).
- [ ] **Android release signing:** set up a keystore. Release builds still use the debug key.
- [ ] **Missing icons:** Rides and History tab icons, and the Disclaimer icon in Settings. Put them in `assets/svgs/`.
- [ ] **Backend:** confirm which push notifications the driver gets and what data they carry.
- [x] **Git:** first commit on `main` and remote added.
- [ ] **IDE:** open `driver_lux_enroute` as its own project. The VS Code and Android Studio run configurations are already there.
