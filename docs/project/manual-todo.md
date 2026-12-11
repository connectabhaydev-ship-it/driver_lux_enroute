# Manual setup TODO (developer)

Last updated: 2026-12-04

Setup steps that can't be done from the code. Tick each one when it's done.

- [ ] **Firebase:** create driver apps for each flavor (`com.luxenroute.driver.dev`, `.staging`, `com.luxenroute.driver`). Add `google-services.json` to `android/app/src/<flavor>/` and `GoogleService-Info.plist` to `ios/config/<flavor>/`. Upload an APNs key for iOS push.
- [ ] **Google Maps keys:** if the keys are restricted to the customer app's package/bundle ID, add the driver IDs (and the Android SHA-1s) in Google Cloud, or make separate keys. Put them in `env/.env.<flavor>`.
- [ ] **Env files:** `DEBUG_EMAIL` and `DEBUG_PASSWORD` are empty. Fill them with a driver test account to prefill login in debug builds. Check the other values are right for the driver.
- [ ] **Google and Apple sign-in:** create Google OAuth clients for the driver IDs and turn on the Sign in with Apple capability for the new bundle IDs.
- [ ] **iOS signing:** choose the Team in Xcode and register the three driver bundle IDs and their provisioning profiles.
- [ ] **App Store ID:** set `APP_STORE_ID` in each `env/.env.<flavor>` once the driver app is on the App Store (iOS "Update Now" link).
- [ ] **Android release signing:** set up a keystore. Release builds still use the debug key.
- [ ] **Missing icons:** Rides and History tab icons, and the Disclaimer, Privacy Policy, Refund Policy, Copyright and Help icons in Settings (the last four show the Terms icon for now). Put them in `assets/svgs/`.
- [ ] **Backend:** confirm which push notifications the driver gets and what data they carry.
- [x] **Git:** first commit on `main` and remote added.
- [ ] **IDE:** open `driver_lux_enroute` as its own project. The VS Code and Android Studio run configurations are already there.
