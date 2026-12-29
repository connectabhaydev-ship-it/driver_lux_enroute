# Decision log

Newest first. One entry per decision: what, why, date.

## 2026-12-29 — Vehicle Details errors under the fields, no toast
Replaces the 2026-12-08 required-field toasts. A missing required image shows its error under the card (`InlineError`, moved from Sign up to `core/widgets`), and Continue / Save scrolls to the first error. Only a missing profile photo still toasts, because that page has no card for it. Now a rule: "Form validation errors".

## 2026-12-21 — Chat button shows the rider's unread messages
Mirrored from the customer app (same code). The chat button on Active Ride and Ride Details is `PeerChatButton`, which owns its `PeerUnreadCubit`, so a screen gets the badge just by placing it (`rideContactActions`). `GET /api/v1/chat/unreadCount?peerId=<riderId>` (`data.{ conversationId, unreadMessages }`, counts every ride with that rider) is called only when the screen opens, not on resume or reconnect. After that each new message from the rider adds one without a call: an MQTT `chat` frame or a `newMessage` push (`senderId` = the rider), de-duplicated by `messageId` across both. Opening the chat pauses counting; closing it sets 0 locally (the server's MQTT `read` is processed async). The badge is `ChatUnreadBadge(compact: true)`, a 16 dp circle (`AppSizes.countBadge`); `AppCircleButton` gained an optional `badge`.

## 2026-12-21 — REST calls use /api/v1
Every path in `ApiEndpoints` is built from one prefix, `_api = '/api/v1'` (same as the customer app), so a build never mixes `/api` and `/api/v1`; `API_BASE_URL` stays the host. Per the backend note, v1 equals the current `/api` for the driver app (the vehicle card extras are ignored). Paths outside the note's list (`version/check`, `webview`, `card`, `booking/valid/time/range`, `s3upload/image-upload-sync`) are assumed to answer under v1 too, as the customer team checked on dev for theirs.

## 2026-12-21 — Reference collection and design screenshots removed
Out of date; API details now come from the doc or sample response the developer provides with each task, designs from the design file.

## 2026-12-16 — Vehicle Details says "VIN Number"
The registration number field's title, hint and error now say VIN number. The API field stays `vehicleRegistrationNumber` and the widget key is unchanged. When filled, it must be a 17-character VIN (letters and digits, no I, O or Q) in every country; the check digit is not verified. A driver with an older registration number saved must correct or clear it before saving Vehicle Details.

## 2026-12-16 — A form comes down evenly with the keyboard
`AppScaffold`'s space under a form (`keyboardGap`) was removed in one frame when the keyboard finished closing, so the form stalled, then snapped 64 px. It now shrinks with the keyboard's height (`AppSizes.keyboardGapFullAt`) and makes up for the covered home-indicator inset. Same as the customer app (`driver-fixes.md` #32).

## 2026-12-16 — Scrolling a form keeps the keyboard open
The keyboard closed on finger down, so the screen resized mid-scroll and jumped. `OutsideTapUnfocus` (used by `CustomFormField` and `OtpField`) closes it only on a real tap outside, and `AppScaffold` and `AppDraggableSheet` no longer dismiss on drag. Search result lists (country picker, conversations) still do, to show more results. Same as the customer app (`driver-fixes.md` #31).

## 2026-12-16 — Text size and weight locked, phone text settings ignored
`TextSettingsLock` (`lib/app/`) keeps the text scale at 1 and ignores the phone's bold text setting, so layouts match the design on every phone, as in the customer app. Trade-off: people who rely on larger or bold text don't get it; raise `AppFonts.maxTextScale` or drop `boldText: false` to allow it. It wraps all of `App`, because toasts sit above `MaterialApp`. Display size / zoom still follows the phone. The older cap on `AppAppBar` actions (`AppSizes.appBarActionMaxTextScale`) stays: it has no effect at 1, but is needed if the max is raised.

## 2026-12-16 — `lottie` removed, `connectivity_plus` pinned
`lottie` and the empty `assets/lottie/` were never used. `connectivity_plus` was `any`; it is now `^7.3.2`, so an upgrade can't bring in a breaking major version. `bloc` stays declared: `flutter_bloc` and `hydrated_bloc` build on it.

## 2026-12-15 — Entry point pinned in the flavor xcconfigs
Each `<Mode>-<flavor>.xcconfig` sets `FLUTTER_TARGET`. `Generated.xcconfig` falls back to `lib/main.dart` (which doesn't exist) when Flutter runs without `-t`, so archiving from Xcode failed.

## 2026-12-15 — No non-exempt encryption (iOS)
`Info.plist` sets `ITSAppUsesNonExemptEncryption` to `false`, so App Store Connect stops asking about export compliance on every build. The app uses only exempt encryption (HTTPS, Keychain); review this if a package or feature adds its own.

## 2026-12-15 — Staging uses the production IDs
One App Store app, so no new bundle ID: the shared test build is the `staging` flavor with the production IDs (iOS `com.luxdc.ios`, Android `com.luxenroute.driver`) and a copy of the production Firebase files. `env/.env.staging` points at the dev server; `production` is kept for live values. Staging and production replace each other on a device, every upload needs an unused build number, and a staging build is for TestFlight only: never submit it for App Store review. Same as the customer app. Replaces the staging part of the 2026-12-12 bundle ID entry.

## 2026-12-15 — Counter at the field's edge
A field's character counter sits 2 px (`AppSpacing.xxs`) from the end edge, as in the customer app (`driver-fixes.md` #28).

## 2026-12-15 — Location and notifications are required for Enroute and Start Ride
`BaseDriverPermissionService` owns both permissions: `requestAll` (dashboard, may be refused) and `ensureForRide` (before the steps where `BookingStatus.needsPermissions`). The step isn't sent until both are on: a dialog says what is missing and why, then the system prompt, then Open Settings, and repeats until granted or closed with ✕. Arrived and Complete Ride are not blocked, so a ride under way can always be finished. Approximate location is accepted (precise is still asked for on the dashboard), and push being unavailable (no Firebase config) doesn't block.
- **Wording:** each permission has one title everywhere ("Turn On Location", "Turn On Notifications" …), from `DriverPermissionX`; there is no generic "Permission Required", and the text is about driving, not one ride.
- **Hidden dialogs:** the launch resume and an accepted offer pushed a page over the open permission dialogs. Both now wait for `settled`; any new automatic navigation from the dashboard must too.
- **Asked once:** only the dashboard (one dialog per permission, no settings dialog on top of a refusal) and the ride steps may ask. Whatever reads the position (`fixes`, `readFix`, `DriverLocationPublisher`, `RideTrackingCubit`) never asks; it follows once location is allowed (app resume, publisher heartbeat, next step). Before, the publisher asked at launch, Active Ride asked on opening, and Android prompted for notifications through two plugins.
- `RideTrackingCubit` follows again after a refusal (its ended stream was kept, so the trail stayed empty).

## 2026-12-15 — Where the app opens with rides under way
One → Active Ride. Several → Active Ride for the one on trip (its GPS trail, from which the server computes the miles, is recorded only there), else Ongoing Rides so the driver picks: guessing could tag the shared location with the wrong `bookingId`. None → Upcoming.

## 2026-12-15 — Ongoing Rides page behind the LUX logo
The logo pushes `OngoingRidesScreen` (`time=present`) over the dashboard; it is not a tab. The Upcoming tab hides these rides (`RideListState.upcoming`), for display only: they stay loaded for paging, the floating card and the launch resume. On open the page shows the rides under way from the Upcoming list at once (`showKnown`: every step and push is already there), **merged into its own cache**, never replacing it (Upcoming is a cache too and may miss some, so the list would shrink and grow back), then **always reloads** silently: its own list isn't updated while it is closed. Its cards and empty state have no entrance animation (`RideListView.animateEntrance`, `AppEmptyState.animateEntrance`): the page transition brings them in.

## 2026-12-15 — Failed route calls: 3 retries, 60 s apart
Active Ride retried a failed (or empty) route call on every location fix. `RideRouteCubit` now waits `TrackingConstants.routeRetryDelay` and retries `maxRouteRetries` times per leg and ends; reopening the screen starts over. A request that never left the phone (`NoConnectionException`, new subtype of `FetchDataException`) doesn't count, so the line loads once back online.

## 2026-12-15 — Pickup reached by another road removes its line
The line to the pickup was cut only within 50 m of the line, so a driver who came another way kept it until Arrived. `RouteProgress.advance(clearAtEnd:)` now removes it within `TrackingConstants.reachedMeters` (100 m) of the pickup, for good. Not when the car is on the line with over 300 m left (passing the pickup before a U-turn). Driver → pickup leg only.

## 2026-12-15 — A drawn route is never fetched again
To avoid billed calls, Active Ride no longer reroutes: a driver who leaves the line, or reopens the screen off the cached pickup line, keeps the drawn line (it may not touch the car). It shrinks again once the car is back on it. Only a new leg or a moved pickup / drop-off fetches. Replaces the reroute rules (3 fixes / 60 s / 5 per leg) and the 2026-12-10 "stale route refetched at once" entry. The customer app still reroutes.

## 2026-12-15 — Finished rides never call the route API
Ride Details of a completed, cancelled or rejected ride (`Ride.isOver`) uses only the route cached for the ride (`RideRouteCubit.restore`), else a straight pickup → drop-off line (`RideRouteState.finishedRoute`), as in the customer app. A time or distance the API lacks then comes from the cached route, else stays hidden; it is never taken from the straight line.

## 2026-12-15 — Maps refit by themselves after 20 s
A map the user panned or zoomed fits its content again after `AppMotion.mapAutoRefitDelay` without a touch (every `AppMap` except pin pickers; `AppConstants.mapAutoRefit = false` turns it off). It only moves the camera over data already in memory: no route or API call. A touch restarts the wait; it pauses while the app is hidden. The maps package doesn't say who moved the camera, so `AppMap` counts a move after a touch as the user's.

## 2026-12-15 — Refit button on every map
`AppMap.showRecenter` (default true) shows `MapFocusButton.recenter`, as in the customer app (driver-fixes #10): Ride Details now has it; Active Ride opts out and keeps its own above the sheet. Two differences: it is hidden when there is nothing to refit (no pins, route or `initialTarget`), and it keeps the `common_map_focusButton` key (no Appium rename) except on a map that shows both buttons, where it is `common_map_recenterButton` (two equal keys side by side would crash).

## 2026-12-15 — Map fit padding capped on small maps
- `AppMap._boundsPadding()` caps the bounds-fit padding (edge + label-chip side room) at 25% of the padded map's short side: the SDK applies it on all sides, and too much makes the fit fail (Android) or zoom out (iOS). Customer driver-fixes #11; #9 was already in.

## 2026-12-14 — Ride offers close on `rideOfferClosed` and on 409
New silent push `rideOfferClosed` (`reason`: taken / expired / withdrawn) is a ride removal: the offer dialog, Ride Details and the list drop the ride, and the `offer_<bookingId>` notification is removed (Android: by tag through flutter_local_notifications; iOS: by collapse id through the `com.luxenroute.driver/notifications` channel in `AppDelegate`, which the plugin can't address). The background handler does the same and passes the push to the running app over an `IsolateNameServer` port, so an open offer closes while the app is in the background. A 409 on `PUT …/assignment/status` with an `OFFER_*` `code` (`ConflictException.code`) closes the offer with that reason and toasts the server's `data`. The list drops the ride locally instead of refetching (same result; a list that isn't open reloads when it opens). Still open: a push that arrives while the app is terminated only removes the notification, so a cached "taken" offer stays in the list until the next load.

## 2026-12-14 — Ride Request screen merged into Ride Details
`RideRequestScreen` is deleted: an open offer (`Ride.isRequest`) opens `RideDetailsScreen` (`/history/details`), so both look the same. Offer mode adds the booking-type title, "Your earning", name/photo only (no chat/call) and a pinned countdown + Accept + red Reject (confirm); expiry returns to Upcoming Rides, and an answer replaces the screen (Active Ride when it can start and nothing else is under way, else Ride Details). Airport details (customer name, terminal, flight) are in their own card under the trip card. Offer mode keeps the `rides_rideRequest_*` keys, so no Appium key was removed.

## 2026-12-14 — Customer driver-fix sheet items 1, 2, 4, 5 applied; 3 skipped
Applied: `AppScaffold.overlayStyle` defaults to dark (Active Ride wraps its map `Scaffold` the same way), `AppDraggableSheet` reports controller size changes, `AppTextStyles.display` → `displaySmall`, and the session-ended dialog uses the `account_logged_out` illustration with "Log In Again". Item 3 (Profile redesign) is skipped: the driver Settings tab keeps its own design (glow icons, avatar beside the name).

## 2026-12-14 — Finished rides in the server's order (QA M12)
The backend now lists `status=completed` / `cancelled` most recently finished first, and any `sortBy` overrides that. Completed and Cancelled no longer send `sortBy`/`sortOrder` (they were by pickup time and last update); Upcoming keeps pickup time ascending. Customer app: done the same day.

## 2026-12-14 — Start ride only in its window (QA M12)
Bookings now send `canStartRide` and `rideStartAllowedAt` (epoch s). `Ride.canStartAt(now)` trusts `canStartRide` or compares now with the allowed time (fallback: pickup − `AppConstants.rideStartLeadTime`, for responses without it, e.g. an accept answer). `RideStartGate` disables Go to Ride (Ride Details) and Enroute (Active Ride) until then, shows "You can start at 1:30 PM", and enables itself at that time if the screen stays open. Card taps and accept answers open Active Ride only when `canGoToRide`. A too-early call's 400 text is shown as-is (existing error toast).

## 2026-12-14 — Overdue chip and automatic cancellation (QA M6)
Bookings now send `isOverdue` (still `scheduled` 15+ min after pickup). Upcoming ride cards and Ride Details show an "Overdue" `AppToneBadge` (warning tone) while the ride is still scheduled (`Ride.showsOverdue`). The backend cancels rides not started within 2 h of pickup (`cancelledBy: system`), so `CancelledBy.system` now reads "Cancelled automatically"; the reason row shows the API's text. Customer app: done the same day.

## 2026-12-14 — Session end on 401: stop, cancel, explain
A login on another device kills this device's token; there's no backend event, so a 401 with a failed refresh is the signal. `UnauthorizedInterceptor` now runs `onSessionEnding` **before** `clearSession`: `DriverLocationPublisher.stop()` (also clears the retained location) then MQTT disconnect. Then `onSessionExpired`: `AuthTokenInterceptor.cancelInFlight()` cancels every authenticated request (shared session `CancelToken`), and a "Signed Out" dialog explains why, one frame later so the redirect to sign-in doesn't drop it. The failed request is rethrown as a cancel, so screens don't also toast. Same change as the customer app.

## 2026-12-12 — Bloc observer logs types only (QA L12)
`AppBlocObserver` logged each full state. That dumped user data, and free text with line breaks (a trip note) split the entry into untagged lines that looked like stray debug prints. It now logs `Bloc: OldState → NewState` types only.

## 2026-12-12 — MQTT socket errors stay inside the realtime service (QA H4)
`mqtt_client` leaves some socket errors unhandled (a write to a dead socket fails `Socket.done`), so losing the network sent a `SocketException` to the bootstrap zone handler. `MqttRealtimeService` now creates each client in a guarded zone: those errors are logged (`MQTT`, warning) and handled as a lost connection with the usual backoff retry. The updates stream has an `onError`; a test injects a fake client. The driver heartbeat also catches a failed location read; the REST fallback was already caught and throttled.

## 2026-12-12 — Earnings total loading dots; Settings photo warmed
While Earnings loads, the banner shows `LoadingDots` (new, `core/motion`) in place of the amount instead of a skeleton, which read as a real "$0". The dashboard precaches the driver's photo (`UiUtils.precacheNetworkImage`) so Settings doesn't show a placeholder; the test harness registers `AuthUseCase` as the app does. Customer app: customer-fixes.md #1, #2.

## 2026-12-12 — Connectivity alerts wait for a settled status
`InternetService` alerts only after the status holds for `AppConstants.connectivityAlertDelay` (2 s), and "back online" only after an offline alert, so the launch-time none → wifi flap shows no toast. "Back online" also needs a TCP connect to the API host (`apiBaseUrl`, `AppConstants.reachabilityTimeout`): a network type doesn't guarantee internet access. Requests are still blocked immediately on a drop. No new package. Ported from the customer app.

## 2026-12-12 — Removed customer-only dead code
Payment-card code (`CardUtils`, card validators, `GroupedDigitsFormatter`, card constants, `credit_card_type_detector`), unused customer enums (`CardFunding`, `GreetingPeriod`, `LocationField`, `PaymentCardAction`, `RideSupportTopic`), the unused `DownloadService` stub and 122 unreferenced ARB keys were removed; the 2026-12-02/03 card entries are history only.

## 2026-12-12 — Open in Google Maps over the map
The active ride's maps button is an `AppCircleButton` above re-center (as in the customer app), with the in-house `directions.svg`. Target: pickup until on trip, then drop-off; an hourly ride on trip has none and opens the plain map (`UrlLauncherUtils.openMaps`).

## 2026-12-12 — Map marker chips show the address
Copied from the customer app: `AppMapMarker.detail` adds the address under the caption (speech bubble with an arrow; border `tertiary`, `primary` for drop-off; lines from `AppConstants.mapLabelAddressMaxLines`). `rideMarkers` passes `Ride.pickup` / `Ride.dropOff`. `mapLabelMaxWidth` 160 → 150. `AppConstants.showMapLabels` turns the chips off on every map.

## 2026-12-12 — Route stop dots centred on the caption line
`RouteStops` centres each `RouteDot` in a box the height of the caption's first line (`TextPainter` with the caption style + `MediaQuery.textScalerOf`) instead of a fixed `vGapXs` offset, so dots stay aligned at any text scale. Copied from the customer app (customer driver-fixes.md #25, done here).

## 2026-12-12 — No leading gap in a padded AppScaffold
`AppScaffold` already adds `md` under the app bar, so a padded body never starts with an `AppSpacing.vGap…`; only `padded: false` bodies and sheets add their own. Swept every driver screen: none had one left (customer driver-fixes.md #8, done here).

## 2026-12-12 — Compact settings rows
Settings tiles are about 54 px high instead of 75 (icon box 36, vertical padding `sm`, gap `sm`), smaller than the design and the customer's profile menu: the developer found them too big.

## 2026-12-12 — Compact ride offer dialog
No icon badge; title and ride type sit beside the ✕, then pickup time and a larger earning, route, vehicle (no box when it has no image). The driver sees what matters without scrolling, also on small phones. Built with `compact` on `AppDialogFrame` and `RideVehicleRow`, `emphasized` on `AppDetailRow`; other screens are unchanged.

## 2026-12-12 — Material icons for four Settings rows
Privacy Policy, Refund Policy, Copyright and Help use generated gold SVGs (24 × 24, solid with cut-outs, like the other Settings icons), added with the developer's approval. The designer's versions can replace them under the same file names. The "never add icons" rule still stands.

## 2026-12-11 — Accepting a ride opens Active Ride
From the request card, Ride Request (replaced by it, instead of Ride Details) and the offer dialog. Not while another ride is under way: Active Ride takes over the shared location (`BaseLocationSharing.bookingId`), so the current rider would lose live tracking. Then the accepted ride just stays in Upcoming (Ride Request shows Ride Details). `RideOfferGate` moved inside `DashboardShell` to reach `UpcomingRidesCubit`.

## 2026-12-11 — PDFs iOS refuses open in the web viewer
iOS in Lockdown Mode refuses every PDF in a WebView (WebKit error 102), so Terms/Privacy showed Retry forever. `AppWebViewScreen` now reloads such a PDF in `DocumentViewerEndpoints`, as Android does; other iPhones still load it directly. Done in both apps.

## 2026-12-11 — Stripe removed
Drivers never add cards, so the card token service, `flutter_stripe`, its ProGuard rules and `STRIPE_PUBLISHABLE_KEY` are gone (approved). The card enums stay: rides show how they were paid. `FlutterFragmentActivity` and the AppCompat themes stay (the photo cropper needs AppCompat). The unused `TERMS_URL` / `PRIVACY_URL` env keys are removed too.

## 2026-12-11 — Static pages get their URL from the API
Ported from the customer app: `features/static_pages` calls `GET /api/webview?status=` and opens the returned `url`, instead of loading the `/:status` redirect (removed, with `EnvironmentConfig.apiUrl`). The URL is cached per page and checked on every open, since a new file means new terms. A `url` without a scheme gets `https://`; an empty `data` shows the error with Retry. The pages are PDFs, which Android's WebView can't show, so there they open in Google's web viewer (`DocumentViewerEndpoints`, public files only); iOS loads them directly. Used by Login (Terms, Privacy) and Settings (Disclaimer, Terms). Both apps show the same documents; they apply to drivers too (developer confirmed). The page is called "Terms and Conditions" everywhere, like the document (the customer app says "Terms of Service").

## 2026-12-11 — Earnings: week in the banner, reload after a ride
The API has only weekly totals (no all-time one), so the banner names its week: dates and payout status sit under the label instead of in a card below. Cached earnings never learned of new rides: when a ride leaves Upcoming, `StaleEarningsCubit` (like `StaleHistoryCubit`) marks them, and the tab reloads silently when it next shows. A refresh on the latest week moves on to a newer one. A payout marked paid by the admin still needs a pull to refresh. The sheet always lists every week: filtering by status hid weeks and could disagree with the banner. Status buttons linked to the week moved it by themselves, so there are none: each week shows its own status, and no `status` is sent to the API. The label is "Weekly Earnings" (design: "Total Earnings"), as the amount is one week's. The payout status is a dot and text (`AppStatusLabel`), like the ride cards: white text on a solid green pill was hard to read.

## 2026-12-11 — Ride requests on top of Upcoming
Open requests show above the other rides so a new offer is seen at once; once accepted, the ride drops to its pickup-time place. Only the display order changes (`RideListState.requestsFirst`): the stored list keeps the server's order, so paging is unaffected. A request on a page not loaded yet moves up only when that page loads.

## 2026-12-11 — Ride offer countdown
The offer dialog, the request card and Ride Request show "Respond in 00:20" with a bar (`RideOfferCountdown`). It runs from the server's `offerRemainingSeconds`, counted from when the response was read (`RideOffer.endsAt`), because the phone's clock can be off; the cache keeps that end, so a restart doesn't start it again. At zero the dialog closes and the card leaves the list locally; Ride Request returns to Upcoming Rides once nothing is open above it. None of this happens while an answer is being sent. Admin assignments (`isOffer: false`) have no countdown.

## 2026-12-11 — Map markers match the customer app
`driver_marker.png` (car) and `pickup_marker.png` (yellow dot) are the customer app's images, and the pickup / drop-off dots are 16 wide (`AppSizes.mapStopMarker`) instead of 24. The location pin and the car's length are unchanged.

## 2026-12-11 — In-app web pages and image viewer
Ported from the customer app. Static pages load `GET /api/webview/:status` (replaced, see the entry above) in `AppWebViewScreen` (`webview_flutter`, approved); the `TERMS_URL` / `PRIVACY_URL` env keys are gone, the backend is the single source. Opened from Login (Terms, Privacy) and Settings (Disclaimer, Terms). Chat photos open in `ImageViewerScreen`, which is not a WebView: that would bypass the image disk cache. Fixed on the way (`customer-fixes.md`): HTTP errors show the error state instead of raw JSON, page events after closing are ignored, a cancelled iOS load isn't an error, and the viewer uses light navigation bar icons. The viewer has the standard app bar with only the back button, instead of the customer app's ✕ over the photo.

## 2026-12-11 — Larger text: buttons grow, app bar actions stop at 2×
`AppButton`'s 52 is a minimum, so its label is no longer cut off at larger text (`customer-fixes.md` #40); it keeps the label's space while loading. An `AppAppBar` action ("Filter") scales up to 2× (`AppSizes.appBarActionMaxTextScale`): the bar's height is fixed, and Material caps its title the same way.

## 2026-12-11 — Request card: Reject is a red link
The request card has a full-width Accept with a red Reject link below (`DeclineRideLink`, shared with `CancelRideLink`), same keys. The ride offer dialog keeps its two buttons (`RideAnswerButtons`).

## 2026-12-11 — Page not found: signed out, and notifications
Signed out, its button says "Back to login". A notification tapped there with no screen below now goes home first and opens from there (`NotificationNavigator`): go_router can't push onto an unknown location.

## 2026-12-11 — Chat messages up to 1000 characters, rating feedback up to 500
The default 200 cut chat messages short. The composer now allows `AppConstants.chatMessageMaxLength` (1000) without a counter (`CustomFormField.showCounter: false`), and the rate-rider feedback `ratingFeedbackMaxLength` (500) with one, as in the customer app (`driver-fixes.md` #22). The API doc gives no limit for either; the developer confirmed the backend accepts both.

## 2026-12-11 — Dashboard tab app bars are 48 high
The 64 dp bar is sized for the back button, which tabs don't have, as in the customer app (`driver-fixes.md` #21). `AppAppBar(centerTitle: true)` (History, Earnings) and `SettingsHeader` use `AppSizes.tabAppBarHeight`; bars with a back button stay 64. In `SettingsHeader` it is a minimum: the title there isn't scale-capped like an `AppBar` title, so a fixed 48 would cut it off above 2× text.

## 2026-12-11 — Field text and one-line captions are not cropped
Poppins glyphs need a 1.4 line; at the design's 100% they were cropped wherever the line is clipped. Field text is now on a 20 px line (`AppSizes.inputTextLine`, `AppTextStyles.inputLineHeight`), as in the customer app (`driver-fixes.md` #20); `AppSpacing.input` keeps one-line fields at 52, and multi-line fields grow 6 px per extra line. One-line `bodySmall` texts with an ellipsis (app bar subtitle, Messages preview) use `captionMediumLineHeight`. `FieldTitle` and captions that wrap stay at 100%: nothing clips them.

## 2026-12-11 — Larger text is one step smaller
The large text looked too big, so every size above Body drops one step in `AppTextStyles`, as in the customer app (`driver-fixes.md` #19): Heading 1 32 → 28, Heading 2 24 → 20, Large Text 18 → 16, button 16 → 14 (line height still 38). Body, captions and weights stay. This overrides the stylesheet sizes and the earlier 16/500 button spec.

## 2026-12-11 — Skeletons end without a flash
`SkeletonSwitcher` shows the content opaque at once and fades the skeleton out on top, as in the customer app (`driver-fixes.md` #18); `skeletonize()` uses it and `EntranceAnimation` is skipped after a skeleton. The driver adds `SkeletonSwitcher.sliver` (a small overlay sliver, no package), so History, Messages and Earnings keep one scroll view with its key and position. The fade goes by the animation's status: the customer's curves cut a skeleton off when it leaves before its own 300 ms are over (`customer-fixes.md` #38). Shimmers follow the app theme, not the phone's dark mode (`SkeletonizerConfig` in `app.dart`).

## 2026-12-11 — Cancel and reject are red links
On a screen, cancel and reject are a centred red `AppTextLink` in the button style under the primary button, as in the customer app (`driver-fixes.md` #17): they are low priority. Ride Details and Active Ride share `CancelRideLink`; its spinner keeps the link's space, so it never touches the button above. Confirm dialogs keep their buttons.

## 2026-12-11 — Scrollable AppScaffold ends clear of the floating card
With `safeBottom: false`, a `scrollable` `AppScaffold` pads its end by the bottom inset (nav bar plus `OnTripCards`), as in the customer app (`driver-fixes.md` #16). The inset is read inside the `Scaffold`, so with `extendBody` it includes the screen's own bottom nav. No screen combines the two yet: the tabs pad their own scroll views.

## 2026-12-11 — Page not found screen
The router's `errorBuilder` shows `PageNotFoundScreen` instead of go_router's default error page, as in the customer app (`driver-fixes.md` #15). The session redirect skips unknown locations (`sessionRedirect`), so a signed-out driver sees the page too instead of landing on Login without an explanation. The button goes back, or through `/splash` (History or Login by session) when there is no previous screen. Android back does the same: go_router throws there without a screen below, which the customer app lacks (`customer-fixes.md` #37).

## 2026-12-11 — Map refit shows the whole trip
`AppMap` fits the route and all markers (`AppMap.fitPoints`), and Active Ride's map button calls `recenter()` instead of zooming onto the driver, as in the customer app (`driver-fixes.md` #14). Content spanning under 100 m (`AppConstants.mapMinFitMeters`, e.g. an hourly ride with the car at the pickup) stays at street zoom instead of zooming in all the way; the customer app lacks this (`customer-fixes.md` #36). `MapFocusButton.recenter` keeps the `common_map_focusButton` key, so Appium tests still find it.

## 2026-12-11 — Upcoming Rides moved into History
The bottom nav is History, Earnings, Settings; History's Upcoming tab (`time=future`, which includes active rides for a driver) replaced Ongoing. A signed-in driver lands on it. `UpcomingRidesCubit` and the launch-time resume (`ActiveRideResumer`) live in `DashboardShell` (`lazy: false`), otherwise pushes and the resume would wait until History is opened. **The History tab is in the URL** (`RoutePaths.historyTab`): a link (tapped push, end of a ride) switches it even when the driver was on another tab. When a ride leaves Upcoming, `StaleHistoryCubit` marks Completed / Cancelled, and each reloads silently once when it next shows (a failed reload stays due).

## 2026-12-11 — Floating ride card on the dashboard
`OnTripCards`, copied from the customer app, shows each ride under way above the nav bar on every tab (a looping, auto-sliding carousel for several). The shell adds its height to the tabs' bottom inset. It reads the loaded Upcoming list, so a ride past the loaded pages has no card. Opening a ride from the card or the resume also rechecks it (`recheck`): a cached ride may have ended while the app was closed. A finished ride reported by the server now leaves the Upcoming list. The carousel's sizing copies are hidden from screen readers (`customer-fixes.md` #35).

## 2026-12-11 — Detail row value uses the free width
`AppDetailRow` capped its value at 40 % of the row, so a date and time wrapped beside a short label. The value now gets everything the label leaves free, as in the customer app (`driver-fixes.md` #13); 40 % is only its minimum beside a long label. The label is measured with the system's bold text too, which the customer version misses (`customer-fixes.md` #34).

## 2026-12-11 — Ride offer dialog over any screen
`RideOfferGate` wraps the signed-in shell and shows `RideOfferDialog` on the root navigator for each offer push (`driverAssigned`), one at a time (others wait). **Once per booking id**, also across restarts (`RideOfferCubit` caches the shown ids; logout clears them), so a booking offered again later is only in the list and the push. ✕, back and outside tap close it without answering; Reject still confirms, because it is final. It closes itself when the offer expires or is withdrawn. Answers reach the list through `RideUpdatesRepository.publish`, without a refetch. The dialog has its own stream (`offerUpdates`), so it doesn't count as the list being open (`takeMissed`).

## 2026-12-11 — Fixed map pins: id includes the point
In `AppMap` the native marker id of a `snap` pin and its label chip includes the point, so a moved pin is removed and drawn again, as in the customer app (`driver-fixes.md` #12). Moving the existing marker could leave it at its old place while another screen covered the map. The car (`follow` / `settle`) keeps one id, so it still glides.

## 2026-12-11 — Pinned sheet handle
The handle of `AppDraggableSheet` stays in place while the content scrolls and still drags the sheet, as in the customer app (`driver-fixes.md` #11). `AppSheetHandle` owns its gaps (16 dp above, 4 below plus the heading's line space), so sheet content never starts with its own gap. In `AppOptionSheet` the bottom gap scrolls with the options.

## 2026-12-11 — Text field side padding (16 dp)
Text fields have 16 dp at the start/end instead of 24, as in the customer app (`driver-fixes.md` #10). Content, `FieldIcon` and the `PhoneField` prefix share one token, `AppSpacing.inputHorizontal`. Plain text without an icon starts 4 dp further in (20, was 28): Material adds the outline border's `gapPadding`. A trailing icon sits at 18: it is centred in Material's 48 dp minimum slot, kept as the password eye's tap target. Both are the same in the customer app.

## 2026-12-11 — Focused field clears the keyboard
A focused field keeps `AppSpacing.keyboardGap` (64) above the keyboard, as in the customer app (`driver-fixes.md` #9). `CustomFormField` and `OtpField` set `scrollPadding`; a scrollable `AppScaffold` without a `bottomAction` adds the same bottom padding while the keyboard is open. It reads the inset above its `Scaffold`, which hides it from the body.

## 2026-12-11 — No leading gap under the app bar
A padded `AppScaffold` owns the gap under the app bar (`AppSpacing.md`), so a screen's body never starts with its own `AppSpacing.vGap…` (customer `driver-fixes.md` #8). Removed from Messages, Rate Rider, Trip Details, Ride Request, Change Password and Driver Details.

## 2026-12-11 — One text field height (52 dp)
Every text field uses the theme's 52 dp `AppSpacing.input`, as in the customer app (`driver-fixes.md` #4). The 72 dp `AppSpacing.inputLg` and the `contentPadding` params of `AnimatedHintField`/`AppSelectField` were removed; `CustomFormField` keeps `contentPadding` only for the chat composer's side padding.

## 2026-12-11 — One button height (52 dp)
Every button is `AppSizes.buttonHeight` (52), as in the customer app (`driver-fixes.md` #3). `AppButton` lost its `height:` parameter, `buttonHeightLg`/`socialButtonHeight` were removed, and the Material button themes use the same minimum height. The chat composer's 40 dp slots moved to `AppSizes.composerAction`. `AppSegmentedControl` is unchanged.

## 2026-12-11 — Checkbox rows have no touch-target slack
`AppCheckbox` dropped its 48 dp minimum height (customer `driver-fixes.md` #1). The row is as tall as its content, the whole row stays the tap target, and screens set the gaps with spacing tokens (#2). Ride Request: `vGapSm` between the note and the booster seat. Vehicle Details needs no extra gap above the airport permit: each document card already ends with `vGapMd`.

## 2026-12-10 — Default field limit
`CustomFormField` without a `maxLength` is capped at `AppConstants.fieldMaxLength` (200) with no counter, as in the customer app (`driver-fixes.md` #7). An explicit `maxLength` shows its counter. Phone and OTP fields keep their own formatter limits. The chat composer and the rate-rider feedback have their own limits since 2026-12-11.

## 2026-12-10 — Field icon tint
`FieldIcon` has `tint` (default true, the field-icon grey); `tint: false` keeps a full-colour asset's own colours, as in the customer app (`driver-fixes.md` #6). No driver field uses it yet.

## 2026-12-10 — App update check (shared with the customer app)
`features/app_update` calls `GET /api/version/check` on every launch (not cached: a stale "force" would block an updated app; a failure means no prompt, so the app never blocks offline). `appType` comes from `AppConstants.appRole` (`AppRole.driver` here → `androidD` / `iosD`; `customer` in the customer app); the rest of the feature is identical in both apps. `AppUpdateGate` wraps the router content and waits until the app leaves the splash. Forced: `UpdateAvailableDialog(force: true)` (new `AppDialog.dismissible: false`) and it comes back after each store visit. The server's `message` replaces the design text when sent. Store links: Play from the package name, App Store from the new `APP_STORE_ID` env key (empty → error toast). The doc has no response example: flags are read from `data`, or from the body if unwrapped.

## 2026-12-10 — Chat: messages lost in a disconnect are sent again
MQTT uses a clean session, so a frame published just before the connection drops is lost and stayed `sending` forever. `ChatCubit` tracks what is awaiting the broker's echo on the current connection. On reconnect it re-reads the newest page and republishes own `sending` messages the server doesn't have (same `messageId`). One older than that page can't be checked and becomes `failed` (manual retry), so the server never gets a duplicate.

## 2026-12-09 — Rider details hidden once a ride isn't ongoing
- Ride Details shows the Customer Details tile only while `TripStatus.showsRiderDetails` (accepted → on trip); finished, cancelled and rejected rides hide the rider's name, phone and photo. Rule in `rules.md` ("Rider privacy").
- A ride the driver rejected shows "Rejected on" (driver status time, else the cancel time) and no "Cancelled by" row.

## 2026-12-09 — Access token logged in development debug builds
- Exception to "never log secrets", requested for API testing: `AuthLocalDataSourceImpl` logs the full access token (tag `Auth`) when a session is read or saved, only when `kDebugMode` is on and the flavor is `development`. Staging, production and release builds never log it.

## 2026-12-08 — Vehicle Details edit uses `PUT /api/driver`
- There is no driver vehicle endpoint (`PUT /api/vehicle` is admin-only vehicle categories), so Settings → Vehicle Details saves through the profile update, sending only the changed fields and the newly picked images (uploaded first). Nothing changed → the screen just closes.
- The sign-up `VehicleDetailsBloc` (auth) gets `ProfileUseCase` (settings) for this, so one screen and one bloc serve both modes. The API doc doesn't say whether a vehicle change needs admin re-approval; the response driver is merged into the session as is.

## 2026-12-08 — Earnings: latest week, response models
- Total Earnings = the selected week's details `totalDriverAmount` (then the summary's `totalAmount`, then the sum of its rides' `driverAmount`), not an all-time sum: payouts are weekly and no all-time endpoint exists.
- The summary arrives **oldest first**; `EarningsWeekModel.listFromJson` (API and cache) sorts weeks newest first by the start day parsed from `weekString` (`MMM dd yyyy to MMM dd yyyy`, `AppConstants.payoutWeek…`), so "latest" = first.
- The filter sheet opens on the root navigator so it covers the dashboard's bottom nav bar.
- Models follow real responses: summary items read every field (`totalAmount`, `paidAmount`, `pendingAmount`, `totalBookings`, `transferDate`, `status`, `weekString`); `bookingList` items are full booking documents, parsed in full and grouped (`RideFare`, `RidePayment`, `RideCancellation`, `RideDispatch`, `RideVehicle`). Not read: `_id` (= `bookingId`), the GeoJSON `…LocationPoint` copies and `__v`.

## 2026-12-08 — Welcome skipped; signed-out drivers land on Login
- The API has social login for customers only (`/api/auth/social/login`: OTP type `UR`, referral code, no driver documents), so the Welcome screen's Google/Apple buttons have nothing to call. Signed-out drivers go to `AuthRoutes.signedOutHome` (Login); Welcome's code and route stay registered (`TODO(welcome)`).

## 2026-12-08 — Vehicle Details: every register field, types from the enum
- Vehicle types come from the `VehicleType` enum (the register doc's `sedan` / `suv` / `businessSuv` / `firstClass`), not `GET /api/vehicle`: the developer removed that call (no load, no failure state, no preselect). The picker shows `VehicleType.label`.
- Required vs optional follows the API doc: only make, plate and the `DriverDocument.isRequired` images block Continue. `vehicleType`, the registration and insurance images were wrongly required before.
- Added every optional field: vehicle name, vehicle photo, registration number, the three expiry dates (`showDatePicker`, today → +20 years, sent `MM-DD-YYYY`), the airport permit (checkbox; its image is then required) and `currentLocation` (the location already read this session, `cachedLocation`; never asks for permission at sign-up, left out when none). Unset fields are left out of the body.
- Screen order (grouped for filling top-down): vehicle type, make, name, plate, vehicle photo → registration number, card, expiry → insurance card, expiry, insurance ID card → driving license, expiry, TCP certificate → inspection → airport permit. `DriverDocument` is declared in that order, so "Please add your …" names the first missing card on screen.
- `vehicleImage` and `airportImage` are now `DriverDocument`s, so `DriverVehicleEntity` drops `imageUrl` / `airportPermitUrl` (one place for image URLs).

## 2026-12-08 — Customer app is read-only from here
The driver project no longer edits `customer_lux_enroute`. Issues found there are reported to the developer first, then listed in `customer-fixes.md` for the customer team; older "customer follow-ups" below are collected there.
## 2026-12-08 — Edge to edge, transparent system bars
- `AppSystemUi.apply()` (bootstrap) sets edge-to-edge with transparent status and navigation bars app-wide; screens pick `AppSystemUi.light`/`dark`, never `SystemUiOverlayStyle.light/dark` (they paint the Android nav bar black).
- Welcome: photo is an `AppScaffold.background` behind both bars; the sign-in card stays inset above it (design). Follow-up: mirror `AppSystemUi` in the customer app.
## 2026-12-04 — Driver auth implemented
- Copied from the customer `auth` feature and switched to the driver API: `ApiEndpoints` keep their names with driver paths (`/api/auth/driver/login`, `/api/driver`, `/api/driver/verify`, driver reset / change password, `/api/driver/profile`, `/api/driver/delete/my/account`), and `OtpPurpose` uses `DR` / `DU` / `DFP`.
- Register (`POST /api/driver`) starts no session: Verify code → Vehicle Details (form + `otpToken` as args) → upload all images in parallel (`BaseFileUploadService`), then register → Sign-up completed. A failed register re-uploads on retry; uploads aren't cached.
- `DriverEntity` replaces `UserEntity`. It is parsed from the API doc's register fields plus `driverId` / `status` / `creationDate` / `insertDate`, now matched to the developer-shared login/profile response (2026-12-08): it also reads `rateCount`/`rateValue` (`DriverRatingEntity`), `isOnline`, `lastSeen`, `currentLocationUpdatedAt`, `receiveFcms` and the `deleted*` fields (`DriverDeletionEntity`); `_id` is only the `driverId` fallback, `__v` is skipped. `currentLocation` may be absent (→ null). Documents are a `DriverDocument` → URL map, and the vehicle fields are grouped in `DriverVehicleEntity`. Expiry dates stay as raw `MM-DD-YYYY` strings.
- Left out until the settings plan: logout, change password, delete account, contact-change OTP and the profile merge (`LogoutCubit`, `updateUser`).
- Bugs fixed in the copied code:
  - the routes cast `state.extra!` without a guard; they now use `requireExtra` → Welcome;
  - a stored session of the wrong shape threw a `TypeError` at start-up; it is now read as signed out;
  - the models used raw casts; they now use the `JsonUtils` readers;
  - a repeated identical resend error didn't toast again, and an empty error could toast;
  - `GeoPoint.toJson` (`latitude` / `longitude`) doesn't round-trip through `fromLatLng` (`lat` / `lng`), so `DriverModel` writes `{lat, lng}`.
- Design text slips fixed:
  - the Welcome tagline says "manage your rides" instead of "book your next ride";
  - Login's button reads "Login";
  - the plate field has a plate hint.
- Waiting for the developer: the Welcome background photo and a light-text logo (`TODO(icon)`). The screen uses a muted background until they arrive.
- Customer follow-ups:
  - `AppImageUploadTile` and the `uploadDash` / `imageUploadTile*` size tokens;
  - the `GeoPoint.toJson` key mismatch;
  - the `requireExtra` guard on the auth routes;
  - the `readSession` shape check;
  - the resend-error toast fix.

## 2026-12-04 — Driver auth plan approved
`plans/auth_plan.md`. Verification by phone (4-digit `DR`/`DFP` codes), not the design's 6-digit email code; forgot password follows the customer flow; Vehicle Details adds image cards for every document `POST /api/driver` requires; Apple/Google show "coming soon"; upload stays on the fast endpoint; design text slips fixed. Rules added: copy built code from the customer app first; designs may contain mistakes (API wins). Customer follow-up: the design-mistakes rule applies there too (the copy-first rule is driver-only).

## 2026-12-04 — Driver app created from the customer app
Same structure, rules, core, tooling and KB as `customer_lux_enroute`; customer features left out at the developer's request (driver screens listed in `plans/driver_app_plan.md`). Entries below this one are inherited from the customer app and kept for their reasoning; ones about customer features (booking, cards, trip history, profile) don't describe code in this app.
- `NotificationNavigator` takes `bool Function() isSignedIn` instead of `BaseAuthService`, so it works before an auth service is registered. `resolveNotificationRoute` returns null (no destinations yet). Follow-up: mirror the `isSignedIn` change in the customer app.
- Router has only `/splash`; auth redirect and dashboard shell return with those features (`TODO(auth)`, `TODO(dashboard)`).
- App name `Lux Enroute Driver` (+ ` Dev` / ` Stg`), so both apps are told apart on a device.
- Kept from the customer app but likely customer-only (review when the driver features are built): card enums, customer ARB strings, `PushNotificationType` values (customer push types). The Stripe service was removed on 2026-12-11.
- Env files copied from the customer app (same backend); `DEBUG_EMAIL` / `DEBUG_PASSWORD` cleared.


## 2026-12-03 — Cancel returns the cancelled booking
`POST /api/booking/cancel` → `data` is the full booking (no example in the API doc; taken from a live response). Parsed with `BookingModel` into `CancelTripState.booking`. `cancelledBy` and breakdown `unit` stay strings (values not documented).

## 2026-12-03 — Every response field is parsed
Developer rule: models parse all fields, used or not (rule in `rules.md` → API integration). Done for vehicle summary (`VehicleOption`), fare estimate (`FareEstimate` + `FareBreakdownItem`, kept on the vehicle), cards (`PaymentMethodEntity`) and booking create (`BookingEntity` with `BookingFare` / `BookingPayment` / `BookingCancellation` / `BookingDispatch`). New enums from the API doc's value lists: `VehicleType`, `FareComponentType`, `DriverStatus`, `DispatchStatus`; `BookingStatus` gains `rescheduled`. Open (no values in the doc, kept as strings): vehicle/card `status`, `paymentStatus`, `transactionStatus(ForTip)`, `refundStatus`. Shapes not documented, kept as raw maps: `sourceDestHistory`, `extendedHoursHistory`, `couponDetails`. A booking's `expiryYear` is 2-digit (`"30"`) while a card's is 4-digit.

## 2026-12-03 — Cards: no list refetch after add or delete
`POST /api/card` returns the saved card in `data`, so Payment adds it to the list locally (`PaymentMethodsCubit.added`); delete removes it locally. `GET /api/card` runs only on open and as a fallback when the add response has no card. (Superseded below: every card field is now parsed.) Rule added: "No refetch after a change".

## 2026-12-03 — Java deprecation warnings shown in full
`android/build.gradle.kts` adds `-Xlint:deprecation` to every `JavaCompile` task, so runs list each deprecated API use rather than javac's "Recompile with -Xlint" note. It's in Gradle because Flutter run configs can't pass javac flags. The warnings come from plugin code, are informational, and don't fail the build. Driver app: mirror as a follow-up.

## 2026-12-02 — iOS permissions: Info.plist keys
iOS plugins build through Swift Package Manager, so `permission_handler` turns permissions on from the `NS*UsageDescription` keys in `Info.plist` (camera, photos, microphone, location). Add any new permission there (the Podfile macros fallback was removed 2026-12-10). After changing them, clear DerivedData.

## 2026-12-02 — Profile photo saves on its own
`ProfileRepository.updateProfilePhoto` uploads via `BaseFileUploadService`, then PUTs only `profilePic`. The cubit reports it on a separate `photoStatus`, so a photo change never pops the Edit Profile screen or clashes with Save Changes.

## 2026-12-02 — File upload is a core service

- `BaseFileUploadService.uploadImage(path)` → URL (`core/services/file_upload_service/`, `S3FileUploadService`, lazy singleton) so any feature can upload without its own data source.
- Uses the fast `POST /api/s3upload/image-upload` (multipart field `image`, public): the URL comes back before the S3 upload finishes and can 404 briefly, or for good if the upload fails. Switch `ApiEndpoints.imageUpload` to `image-upload-sync` if that bites.
- The body is sent as `text/plain`, so the service decodes a string body itself.

## 2026-12-02 — Sign-up: availability → OTP by mobile → register

- Submit: `POST /api/users/verify` `{email, mobile}` (400 with the reason if taken), then `POST /api/otp/create` type `UR` (`AuthRepository.requestSignUpOtp`). The verify screen gets the form through `VerifyOtpArgs.signUp`; after `/api/otp/verify` it calls `POST /api/users` with the `otpToken`, which starts the session.
- Register returns the token in the `Authorization` header like login (shared parsing; no token is an error). `VerifyOtpState.otpToken` is kept so a failed register retries without re-verifying the used code.
- Removed the placeholder `verifyEmail` endpoint; `verifyResetOtp` is now `verifyOtp` (all purposes).

## 2026-12-02 — Forgot password uses the OTP APIs by mobile

- As in the collection: send code `POST /api/otp/create` `{mobile, type: "FP"}`, verify `POST /api/otp/verify` `{mobile, otp, type}` (`data.token` is the `otpToken`), reset `POST /api/auth/password/reset/mobile` `{mobile, newPassword, otpToken}`. `otp` and `otpToken` are sent as numbers. `OtpPurpose.apiCode` holds the customer types `UR`, `UU`, `FP` (the driver app uses `DR` / `DU` / `DFP`).
- Every `mobile` sent to the API starts with `+`: the phone field takes digits only (country code included) and request models use `String.toApiMobile` (`AppStrings.phonePlus`).
- The forgot-password screen asks for a phone number. `VerifyOtpArgs.recipient` holds the number, and the OTP params/events carry `mobile`.
- Kept inside `auth` (no separate `otp` feature yet). `AppConstants.otpLength` is 4. Resend for every purpose hits `/api/otp/create`. Sign-up uses the same flow by mobile (entry above).

## 2026-12-02 — Login token comes from the `Authorization` response header

- `POST /api/auth/login` returns the user in `data` and the raw JWT in the `Authorization` response header. The app sends it back as `Authorization: <token>`, with no `Bearer` prefix, which is what the backend expects. `ApiService.postWithHeadersApiService` returns the body together with the headers (`ApiRawResponse`).
- There is no refresh endpoint, so the stored refresh token is empty, `refreshToken()` returns false, and a 401 signs the user out. `deviceToken` is a TODO.
- `version` comes from the new `BaseAppInfoService` (`package_info_plus`, approved by the developer). It is read once at startup (`registerSingletonAsync`) and shown in the startup report.
- Follow-up (driver app): send the raw token the same way, and add `postWithHeadersApiService` and `BaseAppInfoService`.

## 2026-12-02 — `PressableContainer` drops the press when its route is covered

- A tap that pushed a screen left the press animation paused (covered routes mute their tickers), so it replayed on coming back. The press now resets instantly once the route isn't current, and the tap handler no longer awaits a cancellable animation.
- Follow-up (driver app): same fix in its `PressableContainer`.

## 2026-12-02 — App enums in `core/enums`

- App enums (`TripStatus`, `TripHistoryTab`, `OtpPurpose`, `OtpChannel`) moved to `core/enums/`; each enum's UI text/tone/colour extension lives in the enum's own file (developer's call), so `core/enums` imports Flutter and l10n. `ApiStatus` stays in `core/network` (developer's call); widget-variant and token enums stay with their owner.
- Follow-up (driver app): same rule and `enums_location_test.dart`.




## 2026-12-01 — Dashboard tabs

- `StatefulShellRoute.indexedStack` keeps tabs alive; the tab index comes from go_router, so no Cubit.
- Logout moved Home → Profile (`home_home_logoutButton` → `profile_profile_logoutButton`, approved).
- Removed `core/services/navigation_service/navigation_args/` (empty barrel; args live in `features/<f>/presentation/args/`) and the `bottom_nav_bar_wrapper.dart` stub (replaced by `DashboardShell`).
- Follow-up (driver app): its own tab shell when its design arrives.

## 2026-12-01 — Bottom nav bar (`feature/2026-12-01-dashboard-bottom-nav`)

- **Height 88, not 90.** The design's 90 includes the iOS home-indicator area and is off the 4px grid. The bar is `max(88, bottom inset + 64)` tall: 88 with no inset, and it grows only when the inset would squeeze the tabs.
- **No home-indicator handle.** The black handle in the design is the iOS system indicator, not part of the bar.
- **Top border via a non-uniform `Border`** (top/left/right, same colour) with `AppRadius.navigationBar`; Flutter paints it because the visible colours are uniform.
- **Icons go through `UniversalImage`** (tinted with `color:`). The first version called the generated `.svg()` directly, which breaks the images rule.

## 2026-12-01 — Mute API switch in env
- `MUTE_API` (`true`/`false`) in `env/.env.<flavor>` replaces the hard-coded `_muteApiSwitch` in `EnvironmentConfig`. `muteApi` is still forced off in production. Change the env file and rebuild (envied values are compiled in).
- Driver app follow-up: mirror the key if it gets mock data sources.
## 2026-12-01 — Temporary API mute for screen testing
- `EnvironmentConfig.muteApi` (`MUTE_API` in `env/.env.<flavor>`, see the entry above) makes features use offline mock data sources, so every screen can be tested without a backend. It is always off in production, and startup logs a warning while it's on.
- Auth: `AuthMockRemoteDataSource` implements `AuthRemoteDataSource` (swapped in `inject_auth.dart`). Every call succeeds after `AppMotion.slower`, any email/password/OTP is accepted, and login/verify return a fake session, so routing works end to end.
- New features with an API follow the same pattern: a `<Feature>MockRemoteDataSource`, chosen in `inject_<feature>.dart` by `muteApi`.
- **Follow-up:** set `MUTE_API=false` once the backend is ready.

## 2026-12-01 — Themed interactive toast
- `ToastAlertService` now shows the app's own `AppToast` (`core/widgets/status/`) through `toastification.showCustom` instead of the package's built-in styles (replaces the 2026-12-01 port note that used its type styles).
- Look (updated 2026-12-02): full-width card (`ToastificationConfig.itemWidth: double.infinity`, `AppSpacing.hMd` side margin) tinted with the tone colour (`AppOpacity.toneContainer` fill over `surface`, `AppOpacity.toneBorder` hairline border), bold title in `onSurface`, message in `onSurfaceVariant` (2 lines max each), a quiet 12 dp ✕ (`onSurfaceVariant` at medium emphasis, 24 dp tap area) pinned to the top end, level with the title, `AppRadius.rMd`, level-3 shadow, top-centre, one toast at a time. The countdown still runs (hold to pause) but has no bar.
- Interactive: swipe sideways or ✕ to dismiss; press and hold pauses the countdown (a `Listener` on pointer down/up, so no tap handler is added); closes itself at the end. The countdown is an `AnimationController` in `AppToast`, so no package timer is set; a swipe dismisses without the package's exit animation (the card is already gone).
- No type icons: none are provided. The tone dot carries the meaning. If icons are wanted, they need to be supplied as assets.

## 2026-12-01 — Field errors in red
- Updated 2026-12-01: text field error outline (normal and focused) and error message are red (`colorScheme.error`), matching the OTP boxes' error state (border, message). Yellow (`colorScheme.tertiary`) is only the focus outline.

## 2026-12-01 — Neumorphic circle button
- `AppCircleButton` (back, dialog ✕) is 44 dp and gets its raised look from `flutter_neumorphism_ui` (`FlutterNeumorphism`), added at the developer's request.
- Review of the package: it defaults to 16 px padding (would shrink the icon), a hard-coded colour (`0xFFE8EDF2`) and a raw `GestureDetector` for taps. We pass `padding: EdgeInsets.zero`, theme colours (surface; shadow at `AppOpacity.dragged`) and depth `AppElevation.level4`, and never pass `onTap`: taps stay on `PressableContainer`.
- The design's faint gradient and white rim stay as the inner decoration (the package paints a solid colour only).

## 2026-12-01 — Text field default style

- Pill fields, 52 high (`AppSizes.inputHeight`), 1px border, content padding `AppSpacing.input` (16 start/end since 2026-12-11, was 24; top/bottom = (52 − 20 text line) / 2 = 16 since 2026-12-11, was 19, so the field box itself is exactly 52), set once in `CustomInputDecorationTheme`. (An earlier `constraints: minHeight 52` only padded the whole decorator: the box stayed 48 and the extra went below it.) `CustomFormField` / `AppSelectField` no longer override it. The design's `padding-right: 158` is Figma filler for the hint width, not real padding, so the end padding matches the start.
- Enabled border is the light outline (`outlineVariant`); only the focused border is the accent yellow (`colors.tertiary`, `AppSizes.focusOutline`). The cursor/selection colours are yellow via `textSelectionTheme`. Error borders are unchanged.
- Field text and hint use `AppTextStyles.input` (14 / 500, line height 20 px since 2026-12-11, was 100%). Leading and trailing icons are `FieldIcon` (20px `AppSizes.fieldIcon`, `AppSpacing.inputHorizontal` from the edge, 8 gap = the design's `gap`); `CustomFormField.prefixIcon` is an asset path; `suffixIcon` is a `FieldIcon` (with `onTap` for the password eye, so its padding is tappable too).
- Field icons all go through `FieldIcon(path)`, which draws the asset in a fixed 20×20 box (`BoxFit.scaleDown`, so each asset keeps its designed size; the box sets the size because the SVG renderer derives width from height and wide assets overflowed) in `onSurfaceVariant` grey, so leading and trailing icons always match. The provided `phone`, `lock`, `eye_slash`, `arrow_down` and `person` SVGs had a baked-in 50% fill/stroke opacity that made them lighter than `email`/`eye` under the same tint; it was removed so the tint alone sets the colour (the avatar placeholder uses the same grey).

## 2026-12-01 — Welcome matches the design; button text and icons

- **Welcome intro** (no longer used; file removed 2026-12-16)**:** the provided `welcome_intro.svg` (title, subtitle and illustration in one image) replaces the text title and subtitle, matching the design exactly ("planned" yellow, "ahead" black). It has a screen-reader label built from the existing ARB strings, so it stays accessible and translatable for screen readers.
- **Button text:** `AppTextStyles.button`, 16/500 (developer spec; the stylesheet had no button style). **Button icon:** 20 dp (`AppSizes.iconSm`).
- **Auth logo:** `app_logo.png` (402 × 255, 3x of 134 × 85; dark text for white screens), height 84 (`AppSizes.authLogo`).

## 2026-12-01 — Auth screens and routing

- **Screens are built only from shared components**, plus a DRY `AuthFormLayout` (back, logo, header, scrollable form). One common `VerifyOtpScreen` for sign-up and reset.
- **Router:** features expose their routes and the router composes them. The session drives redirects (`authState` + `authRedirect`). Login and email verification never navigate themselves; starting the session triggers the redirect to Home.
- **Splash:** `/splash` forwards immediately, because the native splash already covers start-up.
- **Home is a placeholder** (title + Logout via `LogoutCubit`, marked `cache: off`) until the Home feature exists.
- **Apple / Google:** buttons show "coming soon" until the sign-in packages are approved. Terms/Privacy open the env URLs via `UrlLauncherUtils.open`.

## 2026-12-01 — Auth domain + data, AuthService

- **Session:** `AuthService` (in the feature, `data/services/`) holds it in memory and persists it in **secure** storage (`KeyConstants.authSession`). It exposes `authState` (`ValueListenable<bool>`, added to `BaseAuthService`) so the router can redirect; the service never imports screens.
- **Refresh:** `refreshToken()` posts to `ApiEndpoints.refreshToken` with a **bare Dio** (not `ApiService`). `UnauthorizedInterceptor` retries on success and signs out on failure.
- **Logout:** a best-effort server call, then always `clearSession()` → `storageService.clearUserData()`.
- **DI:** `injectAuth()` registers `AuthService` and aliases it as `BaseAuthService`, which turns on Bearer tokens. The class-shape test now also allows service construction in `lib/features/*/inject_*.dart`.
- **Structure:** checked against pcs's auth **file layout** only (no code copied): one file per param and per request model, and blocs one folder per flow. Unlike pcs, `AuthService` lives in the feature, not `core/`, so core never imports features.
- **Endpoints** are placeholders (no backend yet), and responses accept `{data: {...}}` or a flat body.

## 2026-12-01 — App icon and native splash

- **Icon** (`flutter_launcher_icons.yaml`, all flavors): generated from `assets/ic_launcher/launcher_icon.png` **as-is**, per the package docs.
  - Android: legacy icons only. No adaptive icon, because the tool's adaptive mode adds an inset and a separate background layer, which changed the artwork. The earlier adaptive files were deleted.
  - iOS: `remove_alpha_ios` is kept, since the App Store rejects icons with transparency. The transparent corners are filled with the icon's own `#000000`; iOS masks the corners, so nothing visible changes.
- **Native splash** (`flutter_native_splash.yaml`): the launcher icon centred on `#000000`. That's the icon artwork's own black, so no square edge shows; it's the token `AppColors.splashBackground`. The splash was first made with `app_logo.png` on `#0F0F0F`, and changed to the launcher icon at the developer's request.
  - Android 12+ crops the splash icon to a circle, so it uses `assets/splash/android12_logo.png` (the launcher icon padded to 1386 px; not bundled).
  - The Flutter `SplashScreen` draws the same icon at `AppSizes.splashLogo` (231 dp = 924 px @4x) on `AppColors.splashBackground`, so the hand-over is seamless. Status bar icons are light.
- **Generator issues, reviewed before committing:**
  - `flutter_launcher_icons` 0.14.4 replaced `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES` with `AppIcon` in `project.pbxproj`. That's a tool bug; the file was reverted, since the AppIcon name was already correct.
  - `flutter_native_splash` reformatted the whole `Info.plist` just to add `UIStatusBarHidden = false`, which is the iOS default. Reverted.
  - **When re-running either tool, revert those two files.**
- **Splash widget key:** `splash_splash_appNameText` now sits on the logo's semantics (it's read as the app name). The value is unchanged, so no QA key was renamed.

## 2026-12-01 — Trip status colours

- The design's blue for "Driver assigned" isn't in the palette. The developer chose **gray (`AppTone.neutral`) for assigned and yellow (`AppTone.warning`) for pending**. No new colour token was added.

## 2026-12-01 — Logo, edit icon, backend images

- **Logo:** the transparent launcher icon is the Lux Enroute logo, so it was moved and renamed to `assets/images/app_logo.png` (`Assets.images.appLogo`). The launcher icon stays in `ic_launcher/`.
- **Edit icon:** `edit_avatar.svg` (provided, replaced `profile_image_edit.svg` 2026-12-09) powers `AppAvatar`'s edit badge.
- **Car images and bank/card logos come from the backend.** Show them with `UniversalImage.network(url)`, never as bundled assets.

## 2026-12-01 — No hard-coded text (rule + test)

- **All UI text comes from ARB** (`context.l10n` / `appL10n`), so every string is translatable and reviewable in one file. `AppStrings` holds only non-translatable symbols.
- **`no_hardcoded_text_test.dart`** matches string literals that start with a word in `Text`/`TextSpan`/`SelectableText` and in user-facing named parameters, across lines. Pure interpolation (`'${a} (${b})'`) and symbols are allowed.
- **Fixed:** the splash placeholder `'${appName} (${flavor})'` became `Text(config.appName)`, since the flavor banner already shows the environment.

## 2026-12-01 — `AppCircleButton` + `AppDialog`, dialog service contract changed

- **`AppCircleButton`** is the generic round button, so close and back share one look (design: the ✕ in the dialog corner). The presets carry the shared widget keys.
- **`AppDialog`** covers all three designs: destructive (Cancel Ride, Logout) and neutral (Delete Account), ringed or plain badge, optional red text action. The badge tints are the tone colour at `AppOpacity.dragged` / `disabledContent`, so no new colours.
- **`BaseDialogService`:** the stub's `showSuccessAlert` / `showErrorAlert` were replaced by `confirm()` → `Future<bool>`, since every design is a confirmation and toasts already cover success/error feedback. `AppDialogService` shows `AppDialog` on the global navigator and returns `false` when none is mounted.
- **Bug fixed in review:** `.back()` would have been announced as "Close".

## 2026-12-01 — `OtpField` without `pinput`

- **pcs used `pinput`; ours is built on Flutter's `TextField`,** under the no-new-packages rule. One invisible field drives the drawn boxes, so keyboard, paste, backspace and SMS autofill stay native.
- **Reviewed from pcs and fixed:**
  - the length was hard-coded to 6 (now `AppConstants.otpLength`);
  - sizes and border width were raw numbers (now tokens: `AppSizes.otpBoxHeight`, `AppRadius.otpBox`);
  - the active colour was primary at 20 % (now the design's yellow `tertiary`).
- **Bugs fixed in our own first draft:**
  - `focusNode` is now required, since the highlight needs it;
  - validation reads `controller.text`, not FormField's stale copy;
  - a tap keeps the caret at the end, so digits are never inserted mid-code.
- **Not built yet:** the "Resend code in 00:00" timer, which comes as its own component.

## 2026-12-01 — Text fields: `CustomFormField`, `EmailField`, `PasswordField`

- **Design:** pill fields with a light outline. Following the token rule, `AppRadius.input` was remapped to `rFull` and the theme's enabled border set to `outlineVariant`, so no call site changes.
- **The label and the text use Body (14/400),** since the stylesheet has no separate label style.
- **From pcs:** the `nextFocusNode` pattern, reviewed before adopting. pcs owned focus inside the field; here the screen owns and disposes the nodes.
- **Password visibility** uses a `ValueNotifier` (no `setState`) and is disposed. The toggle is a `PressableContainer` with a widget key and screen-reader label.
- **Strings** are in the ARB file (`kEmailAddress`, `kEnterYourEmail`, `kPassword`, `kEnterYourPassword`, `kShowPassword`, `kHidePassword`).
- **"Forgot password?" link:** not built yet; it comes with the text-link component.
- **New rule:** code from elsewhere is reviewed for bugs before it's added.

## 2026-12-01 — One loader: `AppLoadingIndicator`

- **Fills the existing stub:** a Material circular indicator with size tokens (16/24/48), a 2 dp stroke, and the theme's primary colour by default; `.page()` centres it.
- **Every loading state uses it.** `AppButton` was switched over, and `single_loader_test.dart` bans raw progress indicators elsewhere.

## 2026-12-01 — `AppButton` (components design, branch `feature/2026-12-01-components-design`)

- **Built from the three designs:** primary (black), destructive (red) and secondary (light gray + border, used for social buttons with an icon). All pills, 56 dp tall, labelled in Large Text 18/500.
- **A custom widget on `PressableContainer`,** not themed Material buttons, so every button has the same press-scale feedback as other tappables.
- **The border colour isn't in the palette,** so it uses the theme's `outlineVariant` (black at 12 %).
- **Loading** cross-fades to a spinner through `AppAnimatedSwitcher`. **Disabled** is dimmed to 38 %.
- **Screen readers** read it as one button via `MergeSemantics`.
- **Not built yet:** the "OR" / "or continue with" dividers and the "Sign Up" text link, which come in later components.

## 2026-12-01 — Build scripts, flavor banner, startup report, focus-node rule

- **`tool/run.sh` and `tool/build_flavor.sh`** (+ `flavor_common.sh`) are ported from the Zippiee driver app. They accept short flavor names (`dev`/`prod`), check the env file (it exists, `FLAVOR` matches, `API_BASE_URL` isn't the placeholder) without printing values, and run `build_runner` first, because `envied` bakes values in at codegen time and a stale build would ship old env values. Extra args pass through to Flutter. Zippiee's iOS env scripts weren't needed: our scheme pre-action already writes `DartDefines.xcconfig`.
- **Flavor banner:** Flutter's `Banner`, DEV or STAGING, yellow (`tertiary`) at the bottom-right for both (the developer's choice). Production shows nothing. Flutter's DEBUG ribbon is off, since it occupied the same corner. Widget key `common_shared_flavorBanner`.
- **Startup report:** `ServiceLocator.logStatus()` (see clean-architecture → Logging). The lazy-instance check is wrapped, because GetIt throws for services registered eagerly.
- **Focus nodes and controllers:** owned by the screen's `State`, passed down, always disposed. `disposables_test.dart` enforces this.
- **Orientation:** nothing is added (no lock, no rule), at the developer's request.
- **pcs reference location:** `~/Documents/Personal/pcs`, used only when asked (docs/project/rules.md → Reference projects).

## 2026-12-01 — Storage behind a contract: `BaseStorageService` + `HiveStorageService`

- Same structure as the alert service: `core/services/storage_service/` holds the `BaseStorageService` contract (`abstract interface class`), the `HiveStorageService` implementation and the barrel.
- DI registers `BaseStorageService` → `HiveStorageService().init()`, and the `storageService` shortcut is typed as the contract. Callers never depend on Hive, so the backend can change in one place, and tests or features can use a fake.
- The API is unchanged. Tests moved to `test/core/services/hive_storage_service_test.dart`.

## 2026-12-01 — Offline-first with HydratedBloc, Hive storage, built-in animations

- **Offline-first through HydratedBloc, with no local database and no response-cache layer.** Each feature bloc persists its data and restores it synchronously when created, so screens show the last data on the first frame, then refresh. This is faster and simpler than a network-level cache: no extra layer, and it's already a dependency. A file/Hive response-cache interceptor was designed but dropped in favour of this.
- **Two HydratedBloc storages.** The cache (default, feature blocs) is cleared on logout via `StorageService.clearUserData()`. Preferences (theme, locale) are kept. Without the split, a logout would also reset the user's theme and language.
- **Hive replaces `shared_preferences`** (`hive_ce`, the maintained community edition; it's already used by `hydrated_bloc`). Plain `Hive.init(path)`, so no `hive_ce_flutter`. Tokens stay in `flutter_secure_storage`.
- **Storage location moved to the app-support directory** (Hive in `hive/`, caches in `hydrated_cache/` and `hydrated_preferences/`). On iOS, Documents can show in the Files app.
- **Animations: Flutter built-ins only**, at the developer's request. Page transitions come from `ThemeData.pageTransitionsTheme` (fade-forwards on Android, Cupertino on iOS). `core/motion/` adds `EntranceAnimation` and `AppAnimatedSwitcher`. New `AppMotion` tokens: `toastDuration`, `entranceSlide`, `staggerInterval`, `maxStaggeredItems`, `stagger(i)`.
- **Removed again:** `animations`, `flutter_animate`, `cached_network_image` and `flutter_cache_manager` (which pulled in `sqflite`). Network images rely on Flutter's in-memory cache.
- **New rule: no new packages without the developer's approval.**
- **Enforced:**
  - `offline_first_test.dart`: feature blocs are `Hydrated*` or carry `// cache: off — reason`;
  - `no_raw_values_test.dart` (formerly `no_raw_spacing_test`): also bans raw `Duration(...)`. The toast's raw 3 s became `AppMotion.toastDuration`.
- **Follow-up (driver app):** same storage, caching and animation setup.

## 2026-12-01 — All widget keys in one folder: `lib/core/widget_keys/`

- Keys had been spread over `core/constants/`, each feature's `presentation/`, and an `app/` barrel, which was hard to find and looked inconsistent. Now **one folder** holds them all:
  - one file per feature (`<feature>_widget_keys.dart` → `<Feature>WidgetKeys`);
  - `common_widget_keys.dart`;
  - the barrel `widget_keys.dart`.
- Keys are plain constants and never import features, so they can live in `core/` without breaking the core→features rule. The `app/` barrel was removed.
- The generator scans only this folder. The rules test also checks that each file name matches a `lib/features/` folder (or `common`) and is exported from the barrel.
- Key values unchanged.

## 2026-12-01 — Widget key classes renamed to `…WidgetKeys`

- `CommonKeys` → `CommonWidgetKeys` (`common_widget_keys.dart`), `<Feature>Keys` → `<Feature>WidgetKeys` (`<f>_widget_keys.dart`), and `app/app_keys.dart` → `app/app_widget_keys.dart`. A bare "keys" name didn't say these are widget/`ValueKey`s, as opposed to storage keys (`KeyConstants`) or navigator `GlobalKey`s.
- **Key values are unchanged** (`common_…`, `splash_splash_page`), so QA's Appium tests and the mapping are unaffected.
- The generator now discovers `*_widget_keys.dart` / `\w+WidgetKeys`. The rules test is `test/architecture/widget_keys_rules_test.dart`.

## 2026-12-01 — Widget keys split per feature, collected in one place

- **`AppTestKeys` (single file) became `CommonKeys` + one `<Feature>Keys` per feature** (`features/<f>/presentation/<f>_keys.dart`). The `…Keys` suffix is the common naming and can't be confused with navigator `GlobalKey`s. Each feature owns its keys, there are no merge conflicts in one 1,000+ line file, and the keys stay `const`-usable. A nested facade like `AppKeys.auth.x` was rejected: Dart has no nested static classes, so it would need instance getters, which aren't `const`.
- **Still one place.**
  - Developers: `lib/app/app_keys.dart` re-exports every keys class (it's in `app/` because `core/` must not import features).
  - QA: the generator discovers every keys class and writes one md/xlsx, so nothing is merged by hand.
- **New checks in `test/architecture/widget_keys_test.dart`:**
  - each class uses only its own prefix;
  - every keys class is exported from `app_keys.dart`;
  - there are no inline `Key('…')` keys;
  - the QA mapping lists exactly the declared keys, so a missed regeneration fails the tests.
- The naming, file format, dating and approval rules are unchanged from the Zippiee driver app.

## 2026-12-01 — Appium widget keys, same system as the Zippiee driver app

- **Copied the driver app's approach as-is:**
  - a central `AppTestKeys` file with `<feature>_<screen>_<element><Type>` names;
  - `// ══ Feature` / `// ── Screen` headers and an `Element | Widget | Action` doc line per key;
  - dated additions after the first rollout, and approval needed for removals or renames;
  - a uniqueness and naming test;
  - `tool/generate_key_mapping.py`, which builds the QA mapping (`docs/appium_keys_mapping.md` + `.xlsx`).

  Reasons: QA already knows this system, and the Appium tooling (Flutter integration driver, key lookups) carries over.
- **Changes from the driver app:**
  - first rollout date 2026-12-01;
  - no chat-kit key file;
  - removed the "How to use" bullets for back-button and OTP keys that don't exist here yet;
  - `AppTestKeys` follows our class-shape rule (`@immutable`, `const AppTestKeys._()`);
  - added a `keys are wired` widget test per screen, so a key can't be declared but left unused.
- **Seeded** with the splash screen (page root + app-name text).
- **Follow-up (Lux Enroute driver app):** same keys file, test and generator.

## 2026-12-01 — All custom taps go through PressableContainer

- **Rule:** custom tappable items are wrapped in `PressableContainer`. `InkWell` / `InkResponse` and tap `GestureDetector`s are banned outside it. This gives one consistent press effect across the app, and accessibility and feedback are handled in one place.
- **`PressableContainer` extended** (not replaced): `onLongPress`, `Semantics(button: true)` + `semanticLabel`, `Feedback.forTap/forLongPress` (matching Material buttons), and `AppMotion.instant` instead of a raw 100 ms.
- `UniversalImage.onTap` now uses it.
- Material buttons are exempt; they already have themed press feedback.
- **Enforced by `test/architecture/pressable_taps_test.dart`** (paren-matched, so multi-line constructors are caught; drag/pan `GestureDetector`s are allowed). Widget tests cover tap, long-press, press scale, semantics and the disabled state.
- **Follow-up (driver app):** same rule and test.

## 2026-12-01 — Class shape: abstract final, DI singletons, @immutable

- **Static-only classes are `@immutable abstract final` with a private `const ClassName._();`.** The private constructor is technically redundant with `abstract final`, but it states the intent explicitly and suppresses the implicit default constructor (pcs convention). It was added to all 35 classes. They can't be instantiated or subclassed, and access is uniform (`AppSpacing.md`). The audit found everything already compliant except the `UrlLauncherUtils` stub.
- **Singletons via GetIt, not hand-rolled.** Services, interceptors, data sources, repositories and use cases are lazy singletons registered in DI. Reasons: one shared instance, lazy creation, and they can still be swapped for fakes in tests (a `static instance` can't). `AppLogger` and `EnvironmentConfig` are the static exceptions, because they're needed before DI.
- **Blocs stay factories.** A singleton bloc would leak state between screens.
- **On performance:** static or singleton access is not measurably faster than an instance call. The gains are no duplicate instances, less allocation, and one obvious place each object comes from.
- **`@immutable`** on every value class and static holder, so the analyzer's `must_be_immutable` check guarantees `final` fields. `package:meta` was added as a direct dependency, because the domain layer must stay pure Dart.
- **Enforced by `test/architecture/class_shape_test.dart`.**
- **Follow-up (driver app):** same rules and test.

## 2026-12-01 — Spacing tokens only, and "reuse first"

- **Removed the `num` space extension** (`16.height` / `16.width`). Its whole purpose was raw numbers. Gaps are `AppSpacing.vGapMd` / `hGapMd`.
- **`PaddingX`:** `paddingAll(double)`, `paddingSymmetric` and `paddingOnly` were replaced by `withPadding(EdgeInsetsGeometry)`, so callers pass token insets (`AppSpacing.allMd`).
- **`test/architecture/no_raw_spacing_test.dart`** fails on numeric literals in `SizedBox(height/width)` and `EdgeInsets.*(…)` outside the token files. It matches across lines, because `dart format` splits these constructors. Added `findForbiddenUsagesMultiline` to `test/support/source_rules.dart`.
- **"Reuse first" rule (docs/project/rules.md):** before creating anything or using a raw value, search for an existing implementation. Use it, or extend it, before creating something new in the shared place. This prevents duplicate helpers and raw values creeping in.
- **Follow-up (driver app):** same rules and tests.

## 2026-12-01 — Icons only from the developer

- **Rule:** never add icons (built-in `Icons` / `CupertinoIcons`, icon packages, downloaded or generated icon files, launcher icon). Every icon is provided by the developer as an asset and used through `Assets`. Missing icons get a `// TODO(icon)` placeholder and a request.
- **Enforced by `test/architecture/no_builtin_icons_test.dart`.**
- `UniversalImage`'s error fallback was a built-in broken-image icon. It is now a plain muted box, and callers can pass a provided icon through `errorWidget`.
- **`cupertino_icons` removed.** Nothing used it, and the rule bans it. `uses-material-design: true` stays because Flutter's own widgets (back button, etc.) need the Material icon font internally. That is framework UI, not icons we add.
- **Follow-up (driver app):** same rule and test.

## 2026-12-01 — Design stylesheet applied (colours, Poppins, typography, light theme)

- **Colour roles.** The stylesheet lists six colours with no roles, so the roles were assigned as follows:
  - black = primary (buttons, text), which suits a luxury brand;
  - green = success / "on";
  - yellow = warning / rating;
  - red = error;
  - white = background and surface;
  - light gray = muted surface.

  This mapping lives in one place (`AppLightTheme.colorScheme` and the semantic `AppColors`). If design wants green as the brand colour, change `primary` there.
- **No invented colours.** Outlines and dividers are black at the M3 opacities (38 % / 12 %). `surfaceTint` is transparent, so white surfaces stay white (M3 would otherwise tint them).
- **Typography → M3 roles.** Heading 1 → `headlineLarge`, Heading 2 → `headlineSmall`, Large Text → `titleLarge`/`titleMedium`, Body → `bodyMedium`/`bodyLarge`, Small Text → `labelLarge`. Letter spacing is 0, since the stylesheet sets no tracking and M3's defaults would add some. Line height uses Poppins' own metrics.
- **"Small Text" is 14 px / 500, the same size as Body.** Kept as specified, because it matches M3 `labelLarge` (the button/label style) exactly. If design meant a smaller caption (e.g. 12 px), change `AppTextStyles.smallText` and map it to `bodySmall`/`labelMedium`.
- **Fonts are bundled, not loaded with `google_fonts`.** That avoids a runtime download, works offline, and needs no extra package. Weights 400/500/600 come from the stylesheet. 700 is added so bold text isn't synthesized. Source: the google/fonts repository (OFL; licence in `assets/fonts/poppins/OFL.txt`).
- **Light-only.** No dark palette exists, so `AppDarkTheme.theme` is null and MaterialApp uses the light theme in dark mode. `ThemeCubit` stays, ready for when dark mode is designed.
- **Component themes:**
  - app bar: flat white, Large Text title;
  - buttons: black pill, 48 dp minimum, Small Text;
  - inputs: filled light gray, black focus ring, red error;
  - card, dialog and bottom sheet: white, with token radii;
  - switch: green when on;
  - tabs;
  - divider.
- **Follow-up (driver app):** same stylesheet, if the driver app shares the brand.

## 2026-12-01 — Layout design tokens (Material 3)

Requested by the developer: every common token except colours, fonts and text styles.

- **Values come from Material 3, not pcs.** pcs's tokens belonged to its own design ("Sovereign Heritage", green-tinted shadows). M3 is the industry standard, and it is what Flutter's widgets already use, so tokens and default component styling agree.
- **Tokens:**
  - `AppSpacing`: 4 dp grid. `smd` (12) and `mlg` (20) fill pcs's gaps without renaming its familiar `sm 8 / md 16 / lg 24`.
  - `AppRadius`: M3 shape scale, with xl = 28.
  - `AppElevation`: M3 levels 0–5 plus a theme-coloured `shadows()` helper. No colour is hard-coded.
  - New: `AppSizes` (48 dp touch target, icon / avatar / component sizes, borders), `AppMotion` (aliases of Flutter's `Durations` / `Easing`), `AppOpacity` (M3 state layers) and `AppBreakpoints` (M3 window size classes, with `context.windowSizeClass`).
- **Semantic tokens** (`AppRadius.button`, `AppElevation.card` …) use the M3 component defaults. When the design arrives, change the mapping in the token file, not at call sites.
- The docs/project/rules.md rule changed from "don't invent spacing" to "use a token, never a raw value". Colours, fonts and text styles stay manual.
- **Follow-up (driver app):** same token files.

## 2026-12-01 — `AppUrls` → `ApiEndpoints`

- Renamed to `ApiEndpoints` and moved to `core/network/constants/api_endpoints.dart`, next to `network_constants`. Only the network layer and remote data sources use it, the common name for a class of API paths. `AppEndpoints` would be ambiguous, since it could mean deep links or app routes.
- **The base URL was moved out.** It's environment config, so `DioApiService` now reads it straight from `EnvironmentConfig.instance.apiBaseUrl`. `ApiEndpoints` holds only relative paths.
- **Follow-up (driver app):** same rename.

## 2026-12-01 — No `setState`

- **Rule:** `setState` is never used. Shared or loaded state goes in a Cubit/Bloc. Purely visual widget-local state uses `ValueNotifier` + `ValueListenableBuilder`. This keeps all logic in testable blocs, keeps rebuilds scoped, and gives one obvious place for every piece of state.
- `StatefulWidget` stays allowed for controller and animation lifecycles. Banning it would force workarounds for things like disposing a `TextEditingController`.
- **Enforced by `test/architecture/no_set_state_test.dart`.** Architecture tests share `test/support/source_rules.dart`.
- **Follow-up (driver app):** same rule and test.

## 2026-12-01 — Interceptor chain and a single logging service

- **Interceptors split by concern.** Connectivity, auth token, unauthorized (refresh + retry), logging. `DioApiService` takes them as a list, and DI composes the chain. Each one can be added, reordered or tested on its own, without touching the transport.
- **401 → refresh once, then retry.** `UnauthorizedInterceptor` is a plain `Interceptor` with a shared in-flight `Future`, not a `QueuedInterceptor`. With a queued interceptor, a retry that 401s again would wait behind its own handler and deadlock. Retried requests are marked in `extra`, so a second 401 signs out instead of looping.
- **`BaseAuthService.refreshToken()`** was added to the contract. If the backend has no refresh endpoint, it returns false.
- **`AppLogger` static facade + pluggable `BaseLoggerService` backends.** It's static so it works before DI and in error zones. Backends let a crash reporter be added later without changing any call sites. Console output is silent in release.
- **Rule enforced by a test**, not just documented. `no_raw_logging_test.dart` scans `lib/` for `print`, `debugPrint`, `dart:developer` and `package:logger`.
- **Follow-up (driver app):** same interceptors, logger service, rule and architecture test.

## 2026-12-01 — Generic `core/` code ported from `pcs`

Requested by the developer: copy everything in `pcs/lib/core` that isn't project-specific. This overrides the "stubs are filled manually" default for these files only.

- **Ported:** network layer, storage / internet / permission / toast-alert services, the auth and dialog **contracts**, theme and locale cubits, pagination model, extensions, infinite-scroll mixin, date/enum/svg/ui utils, validators, `CommonDivider`, `PressableContainer`, `UniversalImage`. The cubits are now provided in `app.dart`, and the services are registered in DI.
- **Not ported:**
  - Design tokens, themes and every token-styled widget (button, fields, app bars, dialogs …). Design values are set manually.
  - pcs domain code: enums, `AuthService`, router, nav bar, notifications.
  - `url_launcher` / `file_picker` / `download` utils. The packages aren't installed, and pcs had them commented out.
- **Fixed while porting:**
  - pcs's custom `FormatException` shadowed `dart:core`. It is now `DataFormatException`.
  - The 401 interceptor never called `handler.next`, so the caller's future never completed. Now it does.
  - The toast service had the error and success colours swapped. It now uses toastification's type styles.
  - Bearer tokens were logged. They are now redacted.
  - pcs had hard-coded English error strings. They are now in the ARB (`kError*`).
  - `PressableContainer` never reset its pressed flag.
  - `ThemeCubit` persisted the enum index. It now persists the name.
  - `InternetService` didn't check connectivity at startup. It now does.
- **`BaseAuthService` is a minimal contract** (`init`, `isAuthenticated`, `token`, `clearSession`). pcs's version imported the login entity from a feature, which breaks the core→features rule.
- **`appL10n`** gives validators and the network layer localized strings without a `BuildContext`, so they can be unit-tested.
- **Follow-up (driver app):** port the same files to `driver_lux_enroute`.

## 2026-12-01 — Structure review against the `pcs` reference

- **Layout unchanged.** `lib/core/` and the feature layout already match the `pcs` template. Env is intentionally different (flavors + `envied`, see below).
- **Stricter analysis.** `strict-casts`, `strict-inference` and `strict-raw-types` are on, plus extra lints (relative imports, single quotes, const/final, `unawaited_futures`, `close_sinks` …). Generated code is excluded so it never blocks `flutter analyze`. Catching these at the stub stage costs nothing; adding them later means mass rewrites.
- **Barrels completed.** Added `core/global/global.dart`, `core/localization/localization.dart` and `navigation_args/navigation_args.dart`, and added navigation_service to `services.dart`. `router.dart` stays out of the barrel because it imports feature screens, and `core/` must not depend on `features/`.
- **pubspec tidied.** Removed the `flutter create` boilerplate comments and grouped the dependencies by concern. Versions and the lockfile are unchanged.
- **Follow-up (driver app):** apply the same `analysis_options.yaml`, barrels and pubspec grouping to `driver_lux_enroute` once it is created.

## 2026-12-01 — Project setup (`feature/2026-12-01-project-setup`)

- **Three flavors** (`development`, `staging`, `production`) with IDs `com.luxenroute.driver{.dev,.staging,}`. Customer prefix because the driver app shares the org (`com.luxenroute.driver…`).
- **env via `envied`**, not `flutter_dotenv`. Follows the flavor guide, which supersedes the env section of the structure template. Values are obfuscated at build time and secrets are git-ignored.
- **Structure only, stub files.** Design tokens, themes, services, network and widgets are empty stubs, filled in manually. Only the wiring needed to run (bootstrap, DI, router, navigation service, bloc observer, splash) is implemented.
- **compileSdk / targetSdk 37** (highest installed). `permission_handler` 13.x requires compileSdk ≥ 37.
- **AGP 9.2.1 + Gradle 9.8.1** (template had 9.1.0 / 9.3.1). AGP 9.1 doesn't officially support SDK 37; 9.2.1 needs Gradle ≥ 9.4.1.
- **iOS uses Swift Package Manager** (Flutter 3.47 default), so there is no Podfile (CocoaPods fully removed 2026-12-10).
- **iOS env pre-action is merged into the scheme's existing `<PreActions>`**. A second `<PreActions>` block is silently ignored by Xcode, so `DartDefines.xcconfig` was never written.
- **`flutter_gen` output** is `lib/generated/assets.gen.dart` (current flutter_gen naming; the template said `assets.dart`).
- **Firebase deferred** until a Firebase project exists per flavor. _(Superseded 2026-12-03: push notifications.)_

- **2026-12-02 — Own blocking loader.** `AppLoadingOverlay` / `AppLoadingOverlayListener` (`core/widgets/dialogs/`) replace the unused `loading_overlay` package (removed): themed, blurs, blocks the back button, no dependency.

- **2026-12-02 — Per-field password toggle keys.** `PasswordField.toggleKey` (default `common_passwordField_visibilityToggle`). Screens with several password fields (reset password, change password) pass a per-field key so each eye toggle is unique for Appium.

- **2026-12-02 — Card add / view / edit.** One `CardDetailsScreen(card:, editing:)` under `/profile/payment` (`add`, `card`, `card/edit`); the saved card travels as go_router `extra` (no card → add mode). A saved card shows only its masked number (full number and CVV are never returned), so the number is editable only when adding. Network detection uses `credit_card_type_detector` behind `CardUtils` (empty input returns every network there, so it's normalised to null); validators check the network's lengths, Luhn and its CVV size. `GroupedDigitsFormatter` formats card number and expiry. Card logos are a `TODO(icon)`.

- **2026-12-02 — Screen logging.** `RouteLogger.attach(router)` listens to the go_router delegate and logs each new location (tag `Route`, debug builds only). A `NavigatorObserver` was not used: it misses `StatefulShellRoute` tab switches. Follow-up: mirror in the driver app.

- **2026-12-02 — Trip History cards.** One `TripHistoryCubit` (HydratedCubit) holds both lists, so Upcoming ↔ Past never refetches; it starts empty until the trips API exists. Status tones follow the new design: pending = gray (`neutral`), assigned = new `AppTone.info`, which renders gray until a blue is added to the stylesheet (`TODO(color)`).

- **2026-12-02 — Tooltips on icon-only taps.** `PressableContainer` takes `tooltip:` (a `Tooltip` with `excludeFromSemantics`, the text doubling as the screen-reader label). Wired into `AppCircleButton` (back / close / custom), `AppBottomNavBar` tabs, `FieldIcon`, the avatar edit badge and the card delete icon. Rule in `rules.md` → Tooltips. Follow-up: mirror in the driver app.

- **2026-12-02 — Home text animations.** Greeting uses `TypewriterText` (types once; the kept-alive tab means it plays when the dashboard opens, not on tab switches). The drop-off entry is an `AnimatedHintField` (read-only `CustomFormField` with a `VerticalTextCycler` hint; tap will open the drop-off search screen), a deliberate exception to "no endless loops": it pauses when its tab is offstage (muted `TickerMode`) and stays on the first text with reduce motion. `CustomFormField` gained a `hint` widget slot; `AppTile` gained `minHeight` (72 on Home). Follow-up: mirror the motion widgets in the driver app.

- **2026-12-02 — Where to? booking form.** A separate `booking` feature screen opened from the Home drop-off field (Home keeps its greeting and saved places). UI only for now: hours, date/time pickers and Continue are TODOs.

- **2026-12-02 — Draggable sheet + shared handle.** The Where to? form sits in a `DraggableScrollableSheet` (peek 0.3 · rest 0.7 · full 1, snapping). The sheet handle is now black 134 × 4 (design) in the bottom-sheet theme, shared by `AppSheetHandle` and modal sheets.

- **2026-12-02 — Choose location: page, not sheet.** Picking places is a full page (keyboard + list need the height; a sheet over the Where to? sheet is cramped). "Choose on map" is a full-screen map with a fixed centre pin (drag the map, not the pin), the Uber/Rapido pattern. Recent destinations reuse the Home `SavedPlaceEntity` and debug fakes until a places API exists (`TODO(places)`: move places into their own feature then).

- **2026-12-02 — Maps and location are services.** `google_maps_flutter` + `location` approved. `BaseLocationService` (device position, permission + settings dialog via `PermissionService`) and `BaseMapsService` (`GoogleMapsService`: Geocoding, Places API (New), Routes API) are GetIt singletons; widgets use `AppMap` only, with our `GeoPoint`/`PlaceAddress` types. Google calls go through a second `ApiService` (`instanceName: googleMapsApi`) without the auth/401 interceptors, so our token never reaches Google; `LoggingInterceptor` masks `X-Goog-Api-Key` and the `key` query param. New Places/Routes APIs chosen because the legacy Places/Directions APIs can't be enabled on new projects. Follow-up: mirror the services in the driver app; Home now uses `AppMap` (current location, `HomeCubit.locate`); the trip-details map is still a placeholder.

- **2026-12-02 — Booking places flow (Rapido-style).** Where to? map only displays pickup/drop-off pins and the route (pickup defaults to the current location). Choose Locations returns as soon as the needed places are chosen (no Continue), and its `booking_chooseLocation_continueButton` / `chooseOnMapTile` keys (added the same day, never released) became `mapButton`; Choose on map's confirm key now backs "Select Pickup / Select Drop". Recent destinations are `PlaceAddress` debug fakes until the API exists.
- **2026-12-02 — One Maps key per platform.** `GOOGLE_MAPS_API_KEY_ANDROID` (Gradle manifest placeholder) and `GOOGLE_MAPS_API_KEY_IOS` (`NATIVE_KEYS` → Info.plist), so each can be restricted to its app in Google Cloud. `EnvironmentConfig.googleMapsApiKey` returns the running platform's key for the web APIs.
- **2026-12-02 — Route guards use `requireExtra<T>`.** go_router also runs a parent route's `redirect` when a child opens, passing the child's `extra`, so a plain `state.extra is T` guard on a parent rejected its children (Book Now → confirmation was redirected). `requireExtra<T>(fallback)` (`router.dart`) checks only when the route itself is the destination. Follow-up: mirror in the driver app if it has extra-based guards.
- **2026-12-02 — Own calendar widget (`AppCalendar`).** Flutter's `CalendarDatePicker` can't show the design's Mon-first full weekday names, the neighbouring months' days or the centred ‹ month › header, so the inline calendar is a small built-in-widgets grid in `core/widgets/calendar` (no package). Follow-up: mirror in the driver app when it needs a calendar.
- **2026-12-02 — Booking reuses the trip Cancel Ride page.** Cancel Ride on the booking confirmation opens trip history's `CancelTripScreen` under a booking route, so there is one cancel page. The booking is mapped to a `TripEntity` until the booking API returns a real trip; until then the id is empty and the duration shows 0 min.
- **2026-12-02 — Reset password toast.** `POST /api/auth/password/reset/mobile` (`mobile` with `+`, `newPassword`, numeric `otpToken` from the `FP` verify). Its toast shows the server's message, or `kPasswordResetDone` when the server says only "Success" (`NetworkConstants.genericSuccessMessage`). Follow-up: mirror for the driver's `/api/auth/driver/password/reset/mobile`.
- **2026-12-02 — Phone country picker.** `PhoneField` shows a flag (emoji from the ISO code, no assets for 245 countries) · dial code ⌄ prefix; data in `CountryPhones` (ported from the Zippiee driver app). Default US; production is locked to it (`EnvironmentConfig.canChangePhoneCountry`). Validation uses the list's lengths and leading digits instead of adding `phone_numbers_parser`. Screens send `+<dial><national>`. Follow-up: mirror in the driver app.
- **2026-12-02 — Get profile API.** `GET /api/users/profile` returns the login-shaped user. Offline-first with **one user record**: the response is merged into the secure session user (`UserEntity.mergedWith`: non-empty new values win, so login and profile data combine), via `AuthRepository.updateCurrentUser`. No call when the Profile tab opens: `DashboardShell` provides `ProfileCubit` and, at dashboard start (also after a restart), fetches only when no user is stored (silent, no toast); pull to refresh re-fetches (alert on failure). `ProfileCubit` is `cache: off` because the session already persists the user. The repository try/catch moved to `core/network/utils/guard_call.dart` (`guardCall`), shared by auth and profile. Follow-up: mirror for the driver's `/api/driver/profile`.
- **2026-12-02 — No mock or fake data.** The app runs on real API data only: the auth/profile mock data sources, the `MUTE_API` env key and the debug fake datasets (saved places, trips, recent destinations, vehicles) are removed. Screens without an API yet show their empty state. Fixtures live only in `test/support/`.
- **2026-12-02 — Update profile API.** `PUT /api/users` sends `firstName` (+ the current `profilePic`); the API doesn't accept email/mobile, so those edits aren't sent yet (TODO). Postman has no response example, so the response user is merged when present, otherwise the sent values are merged into the session (`updateCurrentUser`), with no re-fetch. Screens on the root navigator re-read the stored user on return (`ProfileCubit.syncFromSession`). The envelope-message helpers moved from the auth data source to `core/network/utils/api_message.dart` (`ApiMessage.of` / `.readable`). `receiveFcms` isn't sent; confirm the PUT is partial. Follow-up: mirror for the driver's `PUT /api/driver`.
- **2026-12-02 — Locked fields are greyed out.** `CustomFormField` (and the fields built on it) gets a grey fill (`onSurface` at `AppOpacity.disabledContainer`) when `readOnly` or not `enabled`; text stays full colour (fading the whole field looked washed out). Tap-through fields that open a picker/search pass `greyOutWhenLocked: false` (`AnimatedHintField`, booking pickup / drop-off). Follow-up: mirror in the driver app.
- **2026-12-02 — Change email / phone follows the API, not "verify current first".** _(Email part superseded below.)_ `UU` codes can only go to an unregistered number and email has no OTP, so (approved by the developer) phone = enter new number → `UU` code to it → verify → `PUT /api/users {mobile, otpToken}`; email = enter new email → `PUT {email}`. `UpdateProfileParams` is now partial (only non-null fields are sent; `otpToken` as a number). Follow-up: mirror for the driver (`DU`, `PUT /api/driver`).
- **2026-12-02 — Change email / phone in a dialog, not a sheet.** `ChangeContactDialog` uses `AppDialogFrame`, the shell extracted from `AppDialog` (✕, badge, title, message + custom content); logic unchanged. Root key renamed to `profile_changeContact_dialog` (approved). Follow-up: mirror `AppDialogFrame` in the driver app.
- **2026-12-02 — Email change is verified by OTP too.** `/api/otp/create` and `/verify` accept `email` instead of `mobile` (`ResendOtpParams` / `VerifyOtpParams` take one of them; body built once in `OtpTargetJson`). Email now follows the phone flow: `UU` code to the new email → verify → `PUT /api/users {email, otpToken}`. Key `profile_changeContact_saveButton` removed (unreleased, same day); the Send Code key covers both. Follow-up: mirror for the driver (`DU`).
- **2026-12-02 — Contact change checks availability first, like sign-up.** Before sending the `UU` code, `requestContactChangeOtp` calls `POST /api/users/verify` with only the field being changed (`UserAvailabilityParams`, email or mobile); a taken value shows the server reason and no code is sent. Resend skips the check (already passed). Open: confirm the endpoint accepts a single field (Postman only shows both). Follow-up: mirror for the driver (`/api/driver/verify`).
- **2026-12-02 — Change password API.** `POST /api/auth/password/change {oldPassword, newPassword}` lives in the auth layers (`AuthUseCase.changePassword`, like reset password); the screen uses `ChangePasswordCubit` (profile, `cache: off`). Success toasts the server message (else `kPasswordChanged`) and pops; the session stays signed in (Postman shows no response example; confirm the token isn't revoked). Follow-up: mirror for the driver (`/api/auth/driver/password/change`).
- **2026-12-02 — Delete account API.** `PUT /api/users/delete/my/account` (no body) lives in the auth layers (`AuthUseCase.deleteAccount`); the local session is cleared only after the call succeeds, so a failure keeps the rider signed in. Profile uses `DeleteAccountCubit` (`cache: off`) after the existing confirm dialog; success toasts the server message (else `kAccountDeleted`) and the router shows Welcome. Postman shows no response example. Follow-up: mirror for the driver (`PUT /api/driver/delete/my/account`).
- **2026-12-02 — Cards API (Stripe).** `GET/POST /api/card`, `POST /api/card/default`, `DELETE /api/card/{id}` in the profile feature (`CardRepository`/`CardUseCase`). `flutter_stripe` added (approved): `BaseCardTokenService` → `StripeCardTokenService` tokenizes the typed card via `dangerouslyUpdateCardDetails` + `createToken`, so the API only gets `cardToken` + the safe details Stripe reports (`maskedCard` as `**** **** **** 1234`, scheme, funding, expiry). The list has no bank name, so the tile title is the card scheme (approved). Cards are not cached (`cache: off`, sensitive). Open: no response examples in Postman (list shape read from the description: `data.cardList[]`); `isDefault` isn't sent on add (server decides); Edit Card can't save (no update endpoint); set-default has no UI; card-network logos are TODO(icon). Follow-up: mirror in the driver app if it saves cards.
- **2026-12-03 — Push notifications (FCM).** Merged from the Zippiee driver service and a reference snippet; fixed on the way: `Map.toString()` payloads (now JSON, parsed back by `PushNotificationModel`), the full token being logged in every build (debug builds only now, see below), a settings dialog on every launch when denied (now only logged), `print`/`debugPrint` → `AppLogger`, `shared_preferences` → `BaseStorageService`, and a hand-rolled singleton → GetIt. Taken from Zippiee: one Android channel per kind (`NotificationChannelKind`, names in ARB, id suffix bumped to change importance), data-only pushes shown by the background handler, dedupe of repeated foreground messages, the APNs-token wait on iOS, and route handling (a pure `resolveNotificationRoute` with a sealed route type; readiness ready / wait / drop; no re-navigation to the current screen). Stale local-notification launches on cold start are skipped by saving the handled id. Permission is asked when the dashboard opens (`DashboardShell`), not at startup: `init()` asks for none, and before sign-in the dialog has no context. Foreground: Android shows a local notification, iOS the system banner. A tap with a `bookingId` opens Trip history (Trip details needs the whole trip); anything else stays put; a tap while signed out is dropped. Firebase is configured per flavor by native files (no `firebase_options.dart`); a missing file only turns push off. `deviceToken` comes from `getToken()`, kept despite its deprecation: its replacement `register()`/`onRegistered` returns the Firebase Installation ID, not the registration token the API expects. Open: iOS plist, Push capability and APNs key; staging/production configs; the backend's `type` values and payload keys (read as `notificationId`, `bookingId`, `type`, `title`, `message` from the notification list API); no endpoint for refreshed tokens (sent on login / sign-up only); a monochrome notification icon (TODO(icon)). Follow-up: mirror in the driver app.
- **2026-12-03 — FCM token in debug logs.** The token is logged in debug builds only (`kDebugMode`, and the console logger is off in release) so pushes can be tested from the Firebase console. It's fetched once permission is granted on the dashboard, and logged again on refresh.
- **2026-12-03 — Channels and app badge.** Ride pushes (`bookings`) pop up; `general` (the default channel, used when a push names none) goes quietly to the tray. The icon badge follows Zippiee: `app_badge_plus` (approved) behind `BaseAppBadgeService`, showing the server unread count only. Android channels have `showBadge: false`, and iOS pushes in the foreground and local notifications leave the badge alone. Channel ids are now `bookings_v2` / `general_v2`, because Android keeps a channel's settings once it exists (dev devices that had the brief `general_v2` must reinstall). The badge is cleared on logout. Open: the unread-count endpoint is admin-only, so nothing syncs the badge yet (TODO in `DashboardShell`). What the backend must send: `docs/api/push_notifications_backend.md`. Follow-up: mirror in the driver app.

- **2026-12-03 — Push model from a real backend push.** The first real push (`driverArrived`) sends `title`/`body` (not `message`), camelCase `type`, `driverName`, `ticketId`, `receiverId`, `click_action`, and **no `notificationId`** (the FCM message id stands in for dedupe). `PushNotificationModel` now reads `type` as `PushNotificationType` (`driverArrived`, else `other`; snake_case accepted), plus `driverName` and `ticketId`; everything else stays in `data`. The channel enum's `name(l10n)` was renamed `label(l10n)`: it hid `Enum.name`, so logs printed a closure. Open: the backend's full `type` list and `notificationId` in the push.
- **2026-12-03 — Default card and card row actions.** Every new card is created with `isDefault: true` (adding a card means the rider wants it as primary), so no `POST /api/card/default` call follows; the list marks it default locally. Deleting the default card first makes the first remaining card the default (silently), then deletes it: the server refuses to delete the default (`400`, "set another card as default first") and has no unset-default call. The only remaining card is deleted directly; the backend handles it. Card rows show a small tinted "Default" badge next to the title (not trailing, so the number and holder keep the width) (`AppToneBadge`, yellow warning tint with dark text) and a trailing ⋮ (long press too) that opens `AppDialog.choose` with a yellow `AppDialogTone.accent` badge (Set as default / Remove card; the default card goes straight to the remove confirm). The tile also shows funding (credit/debit), holder name and expiry (red once expired). Key `profile_payment_cardDeleteButton_<id>` kept, now on the dialog's Remove button; `profile_payment_cardMoreButton_<id>` removed, then restored the same day for the ⋮ in the updated design.
- **2026-12-03 — Readable 401 messages.** The server's 401 text is technical ("Access denied. No authorization token provided"). A 401 from a protected endpoint now maps to `kSessionExpired` in `DioApiService`, and the session-expired toast always uses it too. Endpoints in `ApiEndpoints.public` (login, OTP, sign-up, reset, upload) keep the server message, since their 401 can be a real answer (e.g. wrong password). Follow-up: mirror in the driver app.
- **2026-12-03 — Set-default sets or clears.** `POST /api/card/default` now sends `{cardId, isDefault}` (the backend accepts `false` to unset); the Postman doc still lists only `cardId`. Delete of the default card: with other cards, the first remaining one becomes default (silently), then `DELETE`; the only card is deleted directly (backend handles it).
- **2026-12-03 — Permissions.** The dashboard asks for location, then notifications, one after another (`DashboardShell._requestPermissions`); `BaseLocationService.requestPermission` shares one open request with the Home map so system dialogs never stack. The image picker asks for the camera (and photos on iOS) before opening; when not granted (denied or permanently denied) it shows the themed `AppDialog` "Permission Required → Open Settings" (`PermissionService` now uses `BaseDialogService`, whose icon is optional). Android's gallery is the system photo picker, so no `READ_MEDIA_IMAGES` (Play restricts it); `CAMERA` added to the manifest. Location shows the settings dialog only when permanently denied; notifications never do. Follow-up: mirror in the driver app.
- **2026-12-03 — Back from Settings re-checks.** `PermissionService.showOpenSettingsDialog` opens the app settings and waits for `AppLifecycleListener.onShow` (a real hide → show), then returns true so the caller re-checks; location then reads the position without another tap. No app-wide on-resume check: the status bar / control centre only makes the app inactive, so it never triggers. Map focus button icon is a stand-in (`location_pin.svg`) until provided.
- **2026-12-03 — Only our markers on maps.** `AppMap` never shows Google's blue my-location dot (`showMyLocation` removed); the customer's position is shown with our own `AppMapMarkerType.location` pin.
- **2026-12-03 — One shared current location.** `BaseLocationService.lastKnownLocation()` returns the last position read this session (in memory, e.g. by Home), reading the device only when there is none. Booking's pickup and Choose on map use it; Home's focus button still reads fresh and updates it. The pickup field hint shows `kFetchingLocation` while it fills. Follow-up: mirror in the driver app.

- **2026-12-03 — Booking sheet fits its content.** The Booking request `DraggableScrollableSheet` is capped at its measured content height (`MeasureSize`), so dragging up never shows empty space. Checkbox gaps use `sm` on both sides because each row already carries 48 dp touch-target slack.
- **2026-12-03 — Booking map opens in place.** The Booking map starts on `BaseLocationService.cachedLocation` (sync, the position Home read) instead of the default city, and `AppMap`'s first fit uses `moveCamera` (no fly-in); later changes still animate. `GoogleMapsService.addressAt` memoises the last point, so reopening Booking doesn't geocode the same pickup again.
- **2026-12-03 — 2-hour minimum before a scheduled ride.** Pickup slots start at least `AppConstants.pickupMinLeadTime` (2 h) from now; when none are left today, the calendar starts tomorrow. Client-side only; the API doc doesn't say whether the server also checks it.
- **2026-12-03 — Booking API.** `booking` owns every `/api/booking` + `/api/vehicle/summary` call (`BookingRemoteDataSource` → `BookingRepository` → `BookingUseCase`); trip_history's `CancelTripCubit` reuses `BookingUseCase` for the cancel preview + cancel. Parsing follows the Postman doc and the Cards & Bookings guide; response samples still missing for create and cancel preview (time range confirmed: values are strings, read with `JsonUtils.toNum`), so `VehicleOptionModel` / `BookingModel` read the likely keys (`TODO(booking)`) until samples arrive.
- **2026-12-03 — Booking happens on Ride Summary.** Choose your Ride only picks the vehicle (button "Continue", key `booking_chooseVehicle_bookNowButton` kept). Ride Summary lists the cards (`CardUseCase.getCards`, never cached), selects the default, and Continue books on the selected card; no card → error toast. A booking returned as `cancelled` means the card hold failed → error toast, no confirmation. Coupons / referral aren't offered yet (`useReferralCode: false`, no `couponCode`).
- **2026-12-03 — Booking form rules.** Hourly offers 2 / 3 / 4 hours (`AppConstants.bookingHourOptions`, `AppOptionSheet`) and warns that ending early doesn't lower the price. Continue validates places, hours, date & time and, for an airport pickup, terminal + flight number (`AppValidators.flightNumber`: airline code + 1–4 digits). Meet & Greet is sent only with an airport pickup. Vehicles that don't offer the ride type (`mode`) or need more than the booked hours (`minBookingHours`) are hidden. Fares are USD (`AppConstants.currencyCode`; the API sends none).
- **2026-12-03 — Pickup window from the server, cached.** `PickupDateTimeCubit` (`HydratedCubit`, stores only the window, never the rider's choice) limits days and slots with `GET /api/booking/valid/time/range`. Fetched once, when nothing is stored; afterwards read from the cache (the server still validates the time on booking; logout clears it). Until then 2 h / 60 days (`pickupMinLeadTime` / `pickupMaxLeadTime`); a pick made before the window arrives is kept if still valid.
- **2026-12-03 — Follow-up (driver app).** Mirror the shared core additions: `AppOptionSheet`, `AppSelectField.autovalidateMode`, `BookingStatus`, `EnumUtils`-based parsing.
- **2026-12-03 — Fares come from the estimate API.** `/api/vehicle/summary` returns pricing rules, not a fare (sample), so Choose your Ride calls `calculate/estimated/amount` per vehicle in parallel (`data.estimates.amount`); a failed estimate shows "--". `VehicleOption.fare` is null until estimated.
- **2026-12-03 — Ride Summary customer name.** Prefilled with the rider's name; the create API has no passenger-name field, so it's sent as `meetAndGreetUserName` (only with Meet & Greet). Notes go as `note` (max 500). "Edit" focuses the field. Duration / distance are hidden on the vehicle row until wired; estimated time and distance will come from the Google Maps APIs (Directions / Distance Matrix), not the backend.
- **2026-12-03 — Choose your Ride is offline-first.** `ChooseVehicleCubit` is a `HydratedCubit` caching the full vehicle catalogue (API keys, no fares / status / selection). On open the cached vehicles for the trip show at once (filtered by `VehicleOption.offers`), the summary refreshes silently over them (failure → toast, data kept; loader only with no cache), and only vehicles not yet estimated get a fare call. Fares are per trip, so never cached.
- **2026-12-03 — Two sheet handles.** The design's 134 × 4 handle belongs to draggable map sheets (`AppDraggableSheet`); modal sheets (`AppOptionSheet`, country picker) use the Material 3 handle (32 × 4) from the theme. `AppDraggableSheet` keeps its `snapSizes` list identical until the value changes, because the sheet re-snaps on every new list and jumped while its content resized. Follow-up (driver app): mirror `AppDraggableSheet` and the handle tokens.
- **2026-12-03 — Ride Summary shows Where to? read-only.** Hours, terminal, flight number, Meet & Greet and booster seat are `AppDetailRow` lines in the trip card (only those that apply), booked straight from the draft; change them on Where to?. Customer name is locked (grey) until its "Edit" unlocks and focuses it; notes are editable from the start.
- **2026-12-03 — No refocus after a pop.** `FocusResetObserver` (root router + each shell branch) unfocuses on every push, which clears the screen's remembered focus, so a text field doesn't refocus (keyboard reopening) when the pushed page pops. Follow-up: mirror in the driver app.
- **2026-12-03 — Trip History from the booking list.** `GET /api/booking` (Upcoming = `presentAndFuture`, Past = `past`) is parsed into `BookingEntity` and shown as `TripEntity` (`TripModel.fromBooking`); the cache keeps only the `TripEntity` view, to stay small. Confirmed by sample responses: times are seconds (`estimatedTimeTaken`), distances miles (shown in km via `AppConstants.kmPerMile`), `userDetails` → `BookingRider`, `dispatchStatus` can be `exhausted`. Still undocumented (empty in the samples, kept as raw maps): `driverDetails`, `ratingByDriver`, `ratingByUser`. Mapping: a `rescheduled` booking shows as Cancelled, enRoute / arrived / onTrip as Driver assigned, a scheduled one as Driver assigned once `isDriverAllocated` or `driverStatus: accept`. Bookings change on the server, so the lists refresh silently once per opening of the tab.
- **2026-12-03 — Cancellation preview.** Cancel Ride (from trip details and booking confirmation) loads `GET /api/booking/cancel?bookingId=` and shows its `message` under the title (skeleton while loading, own wording on failure). All five preview fields are parsed. No response sample: read from `data`, else the envelope; the envelope's readable message is the fallback when the preview has none.
- **2026-12-03 — Trip maps.** Trip details and Cancel Ride show `AppMap` with the booking map's pins (pickup ring + drop-off dot + route; the location pin when only one end is known), points from the booking's `sourceLocation` / `destLocation`. The route is fetched once per trip and cached (`TripRouteCubit`, id = trip id). `AppMapMarker.label` adds a small chip above the marker, always shown: drawn as its own marker image (`MapLabelBitmap`), because Google info windows open one at a time and only on tap. Booking and trip maps label "PICKUP" / "DROP-OFF"; Home labels "Current Location". Past trips (completed / cancelled) skip the route API and draw a straight pickup → drop-off line; only upcoming trips fetch the driving route.
- **2026-12-03 — Recent drop-offs stored locally.** A held booking (not `cancelled`) saves its drop-off via `BookingLocalDataSource`; Choose Locations shows them as recent destinations (newest first, deduped by place id or label + point, max `AppConstants.recentDropOffsLimit`). Kept in secure storage (`KeyConstants.recentDropOffs`): places are private, and secure storage is cleared on logout. Replaces the planned places-API recents until such an API exists.
- **2026-12-03 — Remove a recent drop-off.** Long-press on a recent destination opens the Remove dialog (same as Remove Card); confirming removes it on screen and from storage, with an "Address removed" toast.
- **2026-12-03 — Booking pushes update one booking, never a list.** Foreground pushes (`BaseNotificationService.pushes`) of a ride type (`PushNotificationType.isBookingUpdate`) make `BookingUpdatesRepository` fetch that booking alone (`GET /api/booking?bookingId=`), and only while a screen listens (Trip history, Trip details / receipt / cancelled via `TripScope`, Booking confirmation); every listener updates from the one response. Fetches for the same id share one call; a push during a fetch adds one follow-up (the running one may predate it). Taps open the screen by `?tripId=`, which loads once (cached per trip). Untapped background pushes cost nothing: the cold-launch silent refresh covers them. Enroute / arrived / onTrip now have their own `TripStatus` (no cancel once on trip). The push spec gives no per-type payload beyond `driverArrived`, so numeric strings (`freeWaitingMins`, `extendedHours`, `amount`, epoch `waitingTimeStartAt`) are parsed but not shown yet.
- **2026-12-03 — Trip History mapping update.** Supersedes "enRoute / arrived / onTrip as Driver assigned" in the Trip History entry above.
- **2026-12-03 — Recent destinations on Home.** Home shows the same list (shared `RecentDestinations`, address on one line via `AppTile.subtitleMaxLines`). It follows `BookingLocalDataSource.recentDropOffChanges`, so a booking or removal updates the live Home tab without refetching; not part of Home's HydratedBloc cache (already stored locally). Tapping a Home recent opens Where to? with it as the drop-off (optional `BookingRequestArgs` extra); `BookingRequestCubit.start` sets it, then the current-location pickup, which loads the route and polyline.
- **2026-12-04 — Env edits force env codegen.** build_runner does not track `env/.env.*`, so `run_codegen` (`tool/flavor_common.sh`) deletes `env_<flavor>.g.dart` when the env file is newer, forcing envied to regenerate. Follow-up: mirror in the customer app.
- **2026-12-04 — Press aborted when a screen opens on top.** `PressableContainer` drops an unfinished press as soon as its route is covered (route `secondaryAnimation`) or its tickers are muted (a shell tab under a root route), so it never finishes or replays on coming back. Mirrored in both apps.
- **2026-12-08 — Precache at app start.** `bootstrap.dart` starts `UiUtils.precacheAssets(PrecacheAssets.paths)` right after binding init, unawaited, so decoding overlaps storage/Firebase/DI. It needs no `BuildContext`: the image configuration comes from `PlatformDispatcher` with `rootBundle`, matching the widgets' cache key. Follow-up: mirror in the customer app.
- **2026-12-08 — Driver bottom nav is a floating bar.** `AppBottomNavBar` restyled to the driver design (black, fully rounded, inset, icon-only, LUX logo first as `leading`, not a tab; `lux_logo.png` includes its pill); tab icons are tinted like the customer bar (active `onPrimary`, others dimmed to `mediumEmphasis`), keeping each SVG's own opacities. Signed-in landing tab: Upcoming Rides. The design's home-indicator handle is a design slip and is not built. Differs from the customer bar on purpose (driver-only design).
- **2026-12-08 — Settings tab.** Ported Logout / Delete Account from the customer app (data layer → `AuthUseCase`, cubits, confirm dialogs). Fixed: `LogoutCubit` no longer emits after the redirect closed it; `logout()` clears the session in `finally`, so a non-`Exception` failure can't leave it signed in. The design's gray (nav rows) vs white (Delete/Logout) cards are kept (`SettingsMenuTile.muted`). The gold logout SVG is tinted `error` in the dialog. Follow-up: mirror both fixes in the customer app.
- **2026-12-08 — Driver Details.** Ported from the customer `PersonalDetailsScreen` (one screen, `editing` flag); it reads the stored driver through `SettingsCubit` (no API call). The photo is the driver's gold rounded square (`DriverPhoto`, taken out of `SettingsHeader`), not the customer's round `AppAvatar`. Email and phone are read-only in edit mode, as in the customer app. Save Changes is pinned at the bottom, as in the customer app. Saving: see "Driver profile update" below.
- **2026-12-08 — Profile photo picked on Sign up.** The photo is picked on Sign up with the customer's circular `AppAvatar` (`avatarProfile`, edit badge, new `filePath` for the picked image) and travels as `SignUpParams.profilePicPath` to Vehicle Details, which seeds it into its documents and uploads it with the rest on register (`POST /api/driver` needs it). Vehicle Details no longer shows a Profile Photo tile (`DriverDocument.isPickedOnSignUp`). Sign up requires the photo (same `kDocumentRequired` toast). The edit badge is now `AvatarEditBadge` (drawn with `UniversalImage`).
- **2026-12-08 — One avatar everywhere.** Every profile photo (Settings header, Driver Details, Sign up) is the customer's circular `AppAvatar`, as the developer asked; the rounded-square `DriverPhoto` and `AppRadius.driverPhotoLg` are removed (supersedes the Driver Details photo note above).
- **2026-12-08 — Vehicle Details required-field toasts; unfocus fix.** No required-field stars (developer's call). Continue shows the inline errors plus a toast for the first missing item in screen order (make, plate via new `kFieldIsRequired`, then documents via `kDocumentRequired`). `context.unfocus()` now unfocuses `primaryFocus` instead of the route scope, which refocused the last field when a sheet/date picker closed (customer-fixes #12).
- **2026-12-08 — Per-country vehicle rules.** `VehicleValidators.forDialCode` picks the rules from the dial code picked on Sign up (`SignUpParams.dialCode`, not sent); a country with its own rules is a subclass in its own file, added to `_byDialCode`. US (`+1`, which Canada shares): plate 1–8 letters/digits with one space/hyphen between groups (state plates, vanity included); Other countries: general rules (plate ≤ 12). Registration number: now a VIN, see 2026-12-16. Make is required (starts with a letter, ≤ 30); model is optional (≤ 40).
- **2026-12-08 — Driver profile update (`PUT /api/driver`).** Ported from the customer profile flow into `settings` (Edit saves the name, photo = upload then `PUT {profilePic}`, email/phone via `ChangeContactDialog`: `/api/driver/verify` → `DU` code → `/api/otp/verify` → `PUT {email|mobile, otpToken}`). The response driver is merged into the session (`DriverEntity.mergedWith`, `AuthService.updateDriver`): empty values keep the stored ones, document URLs merge; no refetch. The response `data` is the full driver, same shape as login (example added to the API doc 2026-12-08); a missing `data` is an error. Differs from the customer: the name save no longer re-sends the unchanged `profilePic`. Vehicle/document fields of the same API belong to Vehicle Details (not built yet).
- **2026-12-08 — Network images cached on disk.** `UniversalImage` renders raster URLs with `cached_network_image` (developer-approved), instead of `Image.network`, which only kept them in memory, so the profile photo downloaded again on every launch and was blank offline. Fades use `AppMotion.fast` (none with reduce motion); semantics as before. Network SVGs still use `SvgPicture.network` (no disk cache). Follow-up: mirror in the customer app (customer-fixes #15).
- **2026-12-08 — Settings → Vehicle Details.** The sign-up `VehicleDetailsScreen` is reused at `/settings/vehicle-details` with `VehicleDetailsArgs.edit(driver)`: fields, type, expiries (parsed from `MM-DD-YYYY`), airport permit and uploaded images (`documentUrls`, shown via `AppImageUploadTile.imageUrl`) prefill from the stored driver, no API call. Open: saving edits (`PUT /api/driver`); Continue only validates in this mode.
- **2026-12-08 — Screen body gets a top and bottom gap.** `AppScaffold` pads a padded body with `AppSpacing.screenWithVertical` (was horizontal only), so content no longer sits flush under the app bar on every screen. Mirror in the customer app (customer-fixes #16).

## 2026-12-09 — Avatar restyle
- `AppAvatar` is a rounded square (`size × AppRadius.avatarRatio`); with no photo it shows the provided `default_avatar.svg` on the yellow tone (`colors.tertiary`). The edit badge is `edit_avatar.svg` on a soft yellow circle (`AppOpacity.badgeTint`), overlapping the bottom-right corner.

## 2026-12-09 — Upcoming Rides
- **"Ride" is the driver app's word** for the job (list, card, details, cancel); UI text never says "trip" (Start/Complete Ride, "On ride"; `onTrip` stays a code name); "booking" stays an API/data term. Copied customer strings were reworded (Ride History, ride details, empty states, sign-up subtitle, notification channel).
- **One `Ride` model.** The booking shape earnings already parsed moved to `features/rides` (`Ride`, `RideModel`) and gained the booking-list fields; earnings imports it. `driverDetails` is typed (`RideDriver`); `ratingByDriver` / `ratingByUser` stay raw maps (no example of their shape).
- **`time=future`, no status filter** (developer's call): active rides and open offers show too. **Cancel** sends `reject` for an open offer (`assigned`) and `cancel` otherwise (the API doc says `cancel` applies after accepting); the ride is removed locally, no refetch.
- **`FareChargeKey`** holds the charge keys seen in responses (the API doc lists none); `FareCharge.key` stays raw so unknown keys survive the cache.
- **Upcoming Rides paginate** (developer: always integrate pagination, now a rule): next page from `offset = rides.length`, `hasMore` = loaded < `totalCount` (an empty page ends it), duplicates by id skipped, a refresh drops an in-flight page; the cache keeps the first page + `totalCount`.
- **Ride Details (2026-12-09), no driver design yet:** built after the customer's Trip Details. The card's "Cancel ›" became "View ride details ›" (customer card link); "Cancel Ride" moved to the details screen, which pops with the ride id so the list removes it (no refetch). Shows the rider (`userDetails`) and the server's `fareBreakdown` lines; the rider's card / payment statuses are not shown to the driver. Key `rides_upcomingRides_cancelLink_<id>` removed (added the same day, never shipped).

## 2026-12-09 — History
- **Tabs → API filter:** Ongoing = `time=present` (enRoute / arrived / onTrip), Completed = `status=completed`, Cancelled = `status=cancelled`, without `time`: with `time=past` the server ignored `status` (completed rides showed on Cancelled). `rescheduled` rides show nowhere (the filter takes one status); ask the backend if they belong under Cancelled. `TripHistoryTab` (unused Upcoming / Past copy) was repurposed; `kUpcoming` / `kPast` / `kNoPastRides*` removed.
- **One paged list:** `UpcomingRidesCubit`'s paging and cache moved into the abstract `RideListCubit` (subclasses give `fetchPage`) and its list body into `RideListView`; History has one `HistoryRidesCubit` per tab (`id` = tab, so each caches apart).
- **Card:** amount = `driverAmount` (as on Earnings), hidden while null; no status on Ongoing (design). Card tap left as a TODO (not designed; Ride Details lives under the Upcoming branch).
- **Empty states are centred** in the space left (new rule "Empty states"): `SliverEmptyFill` in scroll views (History, Upcoming Rides, Earnings), with the nav-bar inset reserved inside it instead of a trailing spacer.

## 2026-12-09 — Ride requests (accept / reject)
- **One list, no tabs:** open offers (`driverStatus: assigned`) arrive in the same paged `time=future` list and the API has no driver-side filter for them, so requests stay in time order with a "New request" badge and Reject / Accept, not on a separate tab. Reject asks to confirm, because a rejected offer is hidden for this driver for good.
- **`CancelRideCubit` → `RideAssignmentCubit`** (accept / reject / cancel); `RideAssignmentListener` owns the toasts for all three screens; sub-screens hand the `RideAssignmentState` to `RideArgs.onAnswer` and the list applies it (`applyAnswer`).
- **Assignment response parsed:** a real cancel answer shows `data.booking` is the full booking (with `userDetails`, `vehicleDetails`), so `updateAssignment` returns a `RideAssignmentResult` (parsed `Ride` + message) and the state keeps the server's ride (accept answers it with `driverStatus: accept`, `driverId`, `isDriverAllocated: true`), topped up with the list-only parts it lacks (`driverDetails`, `fareBreakdown`, `cancellationBreakdown`, ratings, `conversationId`) via `Ride.withListDetailsFrom`; it falls back to the local ride (marked `accept` on accept) when no booking comes back. A failed answer (offer expired / taken) silently refreshes the list, as the doc advises.
- **Ride Request shows everything before answering:** pickup time, rider name and photo (mobile hidden until accepted), vehicle with trip time / distance (in km, under the name, like the customer's `TripVehicleRow`) and fare, booking choices and fare breakdown. The text link is "Reject" (was "Cancel"). Vehicle row and rider tile are shared with Ride Details (`RideVehicleRow`, `RideRiderTile`).
- **2026-12-09 — Gradle daemon: Adoptium JDK 25.** `android/gradle/gradle-daemon-jvm.properties` asks for `toolchainVersion=25` + `toolchainVendor=ADOPTIUM` (Gradle downloads it if missing). JDK 25 because AGP 9.3 lint needs JDK 21+ (`List.removeLast`); Adoptium so Gradle never reuses a daemon started on an editor's bundled JRE (no `jlink`). Same file in the customer app.
- **2026-12-09 — Ride Request is replaced by Ride Details after an answer** (accept now opens Active Ride, see 2026-12-11). Accept or reject → `pushReplacement` to Ride Details for the answered ride (`updatedRide`), so back returns to the list; a rejected / cancelled ride shows no Cancel Ride. go_router drops a replaced route's `push` future, so the list's update travels as a callback in `RideArgs` (`ride` + `onAnswer`) instead of a pop result.
- **2026-12-09 — Ride statuses in the driver's words.** `TripStatus` (copied from the customer app) said "Driver pending / assigned / on the way / arrived"; it now reads New request, Accepted, On the way to pickup, At pickup, On trip, Completed, Cancelled, Rejected. `Ride.tripStatus` puts the driver's answer first (offer → request, reject → rejected, cancel → cancelled), so a rejected ride shows "Rejected" and no Cancel Ride. Rule added to `rules.md`.
- **2026-12-09 — Active Ride.** One map screen for all steps (`PUT /api/booking/ride/current/status`, strict order); the button label comes from `BookingStatus.stepLabel`. Complete Trip asks first (developer). Entry: the Upcoming card of an accepted ride, "Go to Ride" on Ride Details (replaces it), and once per session the earliest ride already under way (cached list, then the first network answer). Each step updates the list through `RideArgs.onProgress` (no refetch); completed → removed and Rate Rider replaces the screen. Real answers (2026-12-09) are `data.booking`, the full booking with `userDetails` (`message` only "Success", so the step's own toast shows); without a booking the ride is moved locally. `POST /api/rating/driver` answers `data: "Rating submitted successfully"`, shown as the toast. An hourly ride has `destName: ""` / `destLocation: {}` (no drop-off) and completes without `coordinates`. New field `driverReleaseHistory` parsed raw (`RideDispatch.releaseHistory`).
- **2026-12-09 — Trip GPS trail.** `RideTrackingCubit` (HydratedCubit per ride, cleared on logout with the screen cache) records points ≥ 20 m apart while `onTrip`, foreground only, and sends them as `coordinates` with `completed` on point-to-point rides. With fewer than two points, pickup and drop-off frame the trail so the server still gets a path. Background tracking (app closed mid-trip) would need background location: not done (since 2026-12-09 the trail continues in the background through location sharing, below). The map shows the cached pickup → drop-off route plus the driver's pin, so no directions call per position.
- **2026-12-09 — Rate Rider from the rider's Review design.** The driver API (`POST /api/rating/driver`) has no tip or question chips, so "Tip for Driver" is dropped and the text speaks of the rider. Stars start at 5 (as designed); Skip sends `isRatingSkippedByDriver: true` without a toast; both end on Upcoming Rides. Chat stays a TODO (no screen or icon yet); call uses `tel:` with the rider's mobile.
- **2026-12-10 — Rate Rider matched to the customer Rate Driver.** Added the rating-star badge (`rating_star.svg`, copied from the customer app), the "Rate your rider" app-bar title, and the rounded feedback box (`CustomFormField.borderRadius` + `AppRadius.inputMultiline`). Tip and question chips stay out (not in the driver API).
- **2026-12-09 — A document sent empty clears the stored one.** `DriverEntity.mergedWith` keeps old values when the response omits them, which also kept a removed vehicle photo. `DriverModel` now collects keys sent as `""` in `clearedDocuments` (not cached), and the merge drops those URLs.
- **2026-12-09 — History cards open Ride Details.** Same screen as Upcoming Rides (pushed on the root navigator from the History tab), so a past ride shows its status, cancellation, rider, vehicle, route, notes and fare breakdown; an Ongoing ride also gets Go to Ride / Cancel Ride. `applyAnswer` / `applyProgress` moved up to `RideListCubit` and `RideArgs.fromList` wires them, so a cancel or step updates the tab that opened it without a refetch.
- **2026-12-09 — Booking lists send an explicit sort.** Per the backend's `GET /api/booking` notes, every list sends `sortBy` / `sortOrder` (`BookingSortBy`, `SortOrder`, copied from the customer app), kept the same across pages: Upcoming `time=future` by pickup ascending; History Ongoing `time=present` by pickup ascending, Completed `status=completed` by pickup descending, Cancelled `status=cancelled` by last change descending (the driver's own rejects / cancels included, shown via `Ride.tripStatus`). `time` and `status` are never sent together (the server ignores `status` then).
- **2026-12-09 — Chat over a shared MQTT transport, built for both apps.** Following the backend's MQTT guide (and the Zippiee setup): one `BaseRealtimeService` connection for the session (`MqttRealtimeService` is the only `mqtt_client` import, app-owned backoff 1 s → 30 s ±20 %, topics re-subscribed after every reconnect), driven by `RealtimeConnectionManager` (login / logout, resume, network back, `status/chat` on foreground / background). Unlike Zippiee, chat **sends** go over MQTT (the API has no send endpoint): optimistic `sending`, `sent` on the broker's echo, then `delivered` / `read` from receipts; a failed publish shows "Not sent. Tap to retry". History is REST (`/api/chat/individual`, `userId=` from the driver app), re-read on open and after each reconnect, since frames sent while offline aren't replayed. Exact topics only, never wildcards (shared broker login). The chat feature is app-agnostic; `ChatConfig` is the only per-app piece (customer-fixes #25). Message ids are UUID v4 from `IdUtils` (`Random.secure`), so no `uuid` package. Not built yet (no design): the inbox (`/api/chat/summary`), unread badge, delete, images, and dropping a `newMessage` push for the open chat.
- **2026-12-09 — Chat design slips fixed.** The composer hint "Describe your complaint…" (copied from support) became "Type a message…"; the header shows the rider's name, plus "Online" while they have the chat open (the design's car line is the customer's view). `send.svg` was reduced to its filled shape (the original referenced its `<defs>` before declaring them).
- **2026-12-09 — Messages, images and chat pushes built without a design.** Inbox `/chats` (Settings → "Messages" row with the unread count, the app's existing row style): paged `GET /api/chat/summary`, name search (`text`, debounced), long-press → confirm → `DELETE /api/chat/{conversationId}`, removed locally. It and the badge refresh on a foreground `newMessage` push and when the inbox / a chat is left (counts and last messages are known stale then); the badge fetches once per run otherwise. The API doc has no response examples: rows read `chatUserDetails` and the last message leniently, and `hasMore` follows full pages (no total). Images: attach → picker (camera / gallery, crop) → `image-upload-sync` (the fast upload's URL can 404 for a moment on the other phone) → `type: image` with `additionalData: [{ url, width, height }]` (size read from the file header); the bubble shows our file until then, a failed upload retries the upload. A `newMessage` tap pushes `/chat?peerId=&name=` (`RoutePaths`, since `core/` can't import the chat args); the open chat suppresses its Android banner (iOS draws its own foreground banner).
- **2026-12-09 — Env regeneration also clears the cached builder part.** build_runner rebuilt `env_<flavor>.g.dart` from a stale `.dart_tool/…/env_<flavor>.envied.g.part`, so new env values (MQTT host/login) compiled in empty and realtime stayed off. `tool/flavor_common.sh` now deletes both; `customer-fixes.md` lists it for the customer app.
- **2026-12-09 — Incoming MQTT topics are matched with `.` and `/` treated alike.** The broker (RabbitMQ MQTT plugin) swaps them, so frames on `…/chat/{id1}.{id2}` arrive as `…/chat/{id1}/{id2}`; an exact match dropped every frame, including the echo that marks a message sent. `MqttRealtimeService.subscribedTopic` maps a frame back to its subscribed topic; publishing still uses the doc's `.` form.
- **2026-12-09 — Driver location over MQTT, also in the background.** Per the backend's MQTT guide, `DriverLocationPublisher` publishes `{driverId, currentLocation:{lat,lng}, sentAt}` to `lux/{env}/driverLocation/{driverId}` (QoS 0, retained) every 4 s for the whole signed-in session (developer: there's no on-duty toggle, and dispatch only offers to drivers with a location under 15 min old), standing still included. A failed publish (offline, no broker) sends `PUT /api/driver` `currentLocation` at most every 60 s (developer). Sign-out clears the retained topic before the connection closes (`RealtimeConnectionManager` orders it). Background: the `location` package's foreground service (notification "Sharing your location", plugin icon until one is provided) on Android, the `location` background mode on iOS; only the "while in use" permission (`requireBackgroundPermission: false`), so no "all the time" prompt. `FOREGROUND_SERVICE_LOCATION` is back in the manifest: Play needs the foreground-service declaration. The position stream uses the trip trail's distance filter because the plugin's settings are shared. The backend guide marks retained/empty location handling as not deployed yet.
- **2026-12-09 — Reconnect after a network switch.** From the Zippiee MQTT guide (§4.5): `InternetService.onStatusChanged` misses Wi-Fi ↔ mobile (online → online), so a dead socket waited for the keep-alive (~40 s). `InternetService.onNetworkChanged` reports the switch; the manager reconnects 1 s later if it still reads connected. The other hardening items of that guide (soft retry ceiling, resubscribe on fail) were not taken (developer).

## 2026-12-09 — Push notifications (driver)
- Push types are the driver's six (`PushNotificationType`). Ride pushes are never trusted for state: a change refetches the ride (`GET /api/booking?bookingId=`), and a cancel or reassign removes it locally. A ride the driver can no longer see counts as removed (`RideUpdatesRepository`).
- `RideUpdatesRepository` is registered eagerly (not lazily), so it catches the push that launched the app. It marks the list stale (`takeMissed`), and Upcoming Rides reloads it on open.
- Tapped pushes are published on `pushes` too (deduped by id). A tap on a ride push opens the Upcoming Rides tab (no screen opens by id yet). A refreshed FCM token is sent with `PUT /api/driver` while signed in.
- Open: a push that arrives in the background and is never tapped doesn't refresh anything. There's no `receiveFcms` toggle yet (no design).
- **2026-12-10 — Dashboard permissions for live tracking.** After location, the dashboard asks for **precise** location (`BaseLocationService.requestPreciseAccuracy`: Android 12+ re-asks with the "change to precise" dialog, then both platforms offer the settings), since an approximate fix is useless for tracking; approximate still works if the driver says no. Notifications now offer the settings dialog on every dashboard open while they're off (developer; replaces the 2026-12-03 "only logged"), because ride offers arrive by push. Already in place and unchanged: background location via the Android foreground service and the iOS `location` background mode (when-in-use only, so no `NSLocationAlwaysAndWhenInUseUsageDescription`; the `location` plugin never references `requestAlwaysAuthorization` on iOS). Not asked: Android battery-optimisation exemption (Play restricts `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`; the foreground service keeps tracking alive).
- **2026-12-10 — Chat history parsed by `_id`; refresh rewrites it.** `GET /api/chat/individual` items carry only `_id` (no `messageId`), so every history message was dropped; `ChatMessageModel` now falls back to `_id`. A refresh replaces the shown and cached history with the server page, keeping only messages it lacks (sending, failed, newer live ones); `ChatMessage.isSameAs` (same id, or sender + type + text + send second) stops duplicates on refresh and late echoes. Mirrors the customer app fix.
- **2026-12-10 — Richer driver location payload and pace.** Per the backend's tracking note, `DriverLocationUpdate` now sends `{driverId, currentLocation, heading, speed, accuracy, recordedAt (epoch ms), bookingId, isMock, appState}`; `sentAt` is gone (replaced by `recordedAt`, the device's reading time). `heading`/`speed`/`accuracy` are left out when the device doesn't report them (iOS `-1`; Android heading `0` while stationary). Pace: every 4 s and on each 20 m fix on a ride, every 20 s idle (replaces the 2026-12-09 flat 4 s); a heartbeat with no fix for a whole interval re-reads the device (`readFix`, no dialogs) so `recordedAt` stays fresh standing still. `bookingId` is linked by `RideTrackingCubit` (Active Ride open → set, `finish` → cleared) through `BaseLocationSharing`; `appState` follows the app lifecycle (`RealtimeConnectionManager`). The REST fallback (`PUT /api/driver`) sends the same fields minus `driverId` (developer: the backend is adding them; until then its validation may reject unknown keys, and the failure is only logged). Open: a ride accepted but not yet opened on Active Ride sends `bookingId: ""`.

## 2026-12-10 — CocoaPods removed from iOS
A stray Podfile (no pods, only `permission_handler` macros) made `flutter run` warn about the CocoaPods integration. Ran `pod deintegrate`, deleted `Podfile`, `Podfile.lock` and `Pods/`, dropped the Pods include from every `ios/Flutter/*.xcconfig` and the Pods ref from `Runner.xcworkspace`. Plugins stay on Swift Package Manager; permissions come from `Info.plist` only. Mirrored in the other app (customer/driver).

## 2026-12-10 — App headers on Google REST calls
The Maps keys are restricted to the app, and Google checks app headers on REST calls (Routes/Places/Geocoding); without them Routes returned 403 `PERMISSION_DENIED`. `GoogleMapsService` sends `X-Android-Package` + `X-Android-Cert` on Android and `X-Ios-Bundle-Identifier` on iOS, from `BaseAppInfoService`. `package_info_plus` gives only a SHA-256 signature, so the SHA-1 comes from `MainActivity` over the `com.luxenroute.driver/app_info` method channel. The SHA-1 of each signing key (debug, upload, Play app signing) must be on the key's Android restriction list.

## 2026-12-10 — Google request models, high-quality route line
`GoogleMapsService` builds the Routes and Places autocomplete bodies from typed request models (`maps_service/models/`) instead of inline maps. Routes asks for `polylineQuality: HIGH_QUALITY` like the customer app, so the line follows streets at street zoom. The customer app still builds these bodies inline.

## 2026-12-10 — Live tracking mirrored from the customer app
Ported from the customer's commit 8264062. Shared `GeoUtils`, `RouteProgress`, `TrackingConstants`, `RouteLeg` + `TripStatus.routeLeg` and the `AppMap` glide. `RideRouteCubit` was extended: `track(ride)` on ride changes, `progress(point)` per accepted fix, one leg at a time, each leg fetched once and cached per ride, and only route changes are written. Hourly rides never fetch pickup → drop-off. The car comes from the driver's own `fixes` stream through `LocationFixFilter`, never MQTT. Fixes made while porting:
- a moved pickup now refetches pickup → drop-off (`RouteProgress.from`);
- a stale in-flight route response is dropped;
- the glide clock is the frame time stamp;
- after more than 15 s of silence the car settles instead of gliding 5 s behind;
- the car has its own marker id (`driver`), so it no longer clashes with a one-end `location` pin;
- the trail skips `0,0` / NaN points.
The publisher already sends the customer's full payload; it now drops NaN readings (they broke `jsonEncode`) and never publishes a `0,0` fix. The car is `driver_marker.png`. Open: `docs/api/mqtt_backend.md` exists only in the customer repo.
- **2026-12-10 — Messages inbox deferred to the next phase.** `AppConstants.messagesInboxEnabled = false` hides the Settings "Messages" tile and skips `UnreadChatsCubit`, so `/api/chat/summary` and `/api/chat/unreadCount` are never called. Code, route and widget keys stay; in-ride chat is unaffected. Flip the flag to restore (`TODO(next-phase)`).
- **2026-12-10 — Stale driver → pickup route refetched at once (replaced 2026-12-15: never refetched).** That leg starts at the driver's position when fetched, which goes stale when the screen reopens elsewhere (cache or stored fix). `RideRouteCubit` trusts it only after a live fix matches it; the first fix off an unconfirmed route refetches from that fix immediately (within the reroute cap, no cooldown). Beyond the customer app: `customer-fixes.md` #32.
- **2026-12-10 — Checkbox check mark.** `AppCheckbox` on-state is a filled black box with a white tick (`assets/svgs/check.svg`), drawn to match the developer's reference at their request; replaces the inner filled square. `AppRadius.checkboxFill` removed (unused).

- **2026-12-12 — Content runs behind the home indicator.** `AppScaffold` no longer wraps a scrollable body in a bottom `SafeArea` (that left an empty band above the gesture handle). The scroll view pads `context.bottomInset` itself, and a `bottomAction` gets its own bottom `SafeArea`. Non-scrollable bodies keep the `SafeArea`.

- **2026-12-12 — Route stop dot alignment.** `RouteStops` centres each `RouteDot` in a box one caption line tall (`TextPainter` + text scaler), so it stays on the caption line at any font size; matches the customer app (driver-fixes #25).

## 2026-12-12 — iOS production bundle ID is `com.luxdc.ios`
The driver app already exists in App Store Connect (Apple ID 6454786994, SKU LuxEnrouteDriver) under `com.luxdc.ios`, so the iOS production configs use it. Android and the dev/staging iOS IDs stay on `com.luxenroute.driver*`.

## 2026-12-12 — Debug login moved out of env
`DEBUG_EMAIL` / `DEBUG_PASSWORD` left the env files; the test login is `AppConstants.debugEmail` / `debugPassword`, still gated by `EnvironmentConfig` (debug, non-production only), so changing it needs no build_runner. Mirrors the customer app.

## 2026-12-12 — Device QA pass 2 (both apps, applied in each)
- Money: `CurrencyUtils.format` always shows `AppConstants.currencyDecimals` (2) places, rounded half up with `CurrencyUtils.round`, so one value reads the same everywhere ($628.27, not $628.26 in one place).
- Dates: `DateTimeUtils.format` returns non-breaking spaces, so a date or time never wraps mid-way; lines break only at separators.
- Narrow screens / large text: `WordFitText` shrinks a word that can't fit instead of splitting it (re-measures, as Android text scaling is nonlinear); segment, chip and nav labels scale down (`FittedBox`); tile titles allow 2 lines; `AppBreakpoints.narrow` (360) stacks or collapses dense layouts.
- Dialogs: every simple title + message dialog has an icon badge (permission: existing assets; Complete Trip: new filled `complete_trip.svg` on the neutral badge, as a thin gold tick on the yellow badge didn't read).
- Driver: permission explanations before the system prompts (`PermissionService.explain`; location inside `DeviceLocationService`, so it shows whoever asks first); sign-up marks the photo and terms inline in one pass; earnings weeks are a vertical list.
- Customer: past trips reuse the cached route (no request); the booking sheet opens to fit its form (`AppDraggableSheet.openToContent`); the plate stays on finished rides.
- Open (backend): the "You will be charged" capital Y is the server's cancellation text (L6); older bookings keep their saved "Sector 70, Sector 70" address.

## 2026-12-14 — Map fit waits until the map is uncovered
Mirrored from the customer app: a fit requested while a closing screen still covers the map was lost (points overlapping, zoomed far out). `AppMap` now fits after the frame (new label padding applied) and, if a screen still covers its route, when that transition ends. Labels redraw only when their look changes.

### 2026-12-14 — Ride offer dialog restyle
New design: vehicle card on top, pickup time + earning inside the route card (`RouteCard.header`), countdown left-aligned with a green bar, full-width Accept with a red Reject link (`DeclineRideLink`, same key). `RideAnswerButtons` removed; the offer dialog now follows the cancel/reject link rule.

## 2026-12-14 — Re-offered rides show the offer dialog again
Dispatch offers a booking up to 3 rounds (30 s each, 120 s apart); the dialog remembered shown offers by booking id, so later rounds only showed on the History card. Shown offers are now keyed by `Ride.offerKey` (id + `dispatchRound` + `offerStartedAt`, server values only, cache key `seenOffers`), and each Upcoming list fetch also feeds its open offers to the dialog, since offers have no MQTT topic and a re-offer push can be missed. The unused `booking/{id}` topic (customer tracking only) was removed from `RealtimeTopics`.

## 2026-12-14 — Ride Details and Ride Request share one layout
Both use `RideOverviewCard` (rider + vehicle in a white inner card + booking ID) and `RideTripCard` (date with status/earning/cancellation lines, stops, then note and booster seat). The booking choices (`RideExtraDetails`: hours, terminal, flight, sign name) sit inside the trip card after the stops, styled like a stop (accent caption over the value, dividers); booking ID moved out of it; booster seat and meet & greet are read-only ticks under the note; keys kept. Chat/call on Ride Details only when `showsRiderDetails` (shared `rideContactActions`, also used by Active Ride); Ride Request stays name and photo only.

## 2026-12-14 — A refused answer on an offer removes it
A broadcast offer goes to several drivers and the first `accept` wins; the server sends the others no push, so their dialog and countdown keep running. When the server refuses an answer on an open offer (400/403/404/409/422, not a network failure), `RideAssignmentCubit` publishes `RideRemoved(unavailable)`: the dialog and Ride Details close with "This ride is no longer available.", the list drops it, with no refetch. Asked the backend for a push to the other drivers and a fixed error code.

### 2026-12-14 — Booked hours styled like the note
On Ride Details / the offer, booked hours show in `RideTripCard` as a label + text row like the note (first footer row, key `rides_rideDetails_hoursRow` kept), replacing the stop-styled `RideExtraDetails` (removed).

### 2026-12-14 — "Ride" wording everywhere
UI strings no longer say "trip": Start Ride, Complete Ride, Ride started/completed, status "On ride", permission rationales. ARB key names (`kStartTrip` …) and widget keys unchanged.

### 2026-12-14 — Distinct ride status colours
Live statuses were all gray (`info` = gray, no blue in the stylesheet). Palette only: request yellow, accepted gray, on the way / at pickup black (`inverse`), on ride and completed green (different lists), cancelled / rejected red.

### 2026-12-14 — Ride Details vehicle row matches the customer layout
- The overview card's vehicle row now shows the fare at the end of the row with the large title (car image · name · "12 min - 4.6 Km" · fare), like the customer's `TripVehicleRow`. The fare-under-name variant (`fareBelowName`) is removed.
- Trip distance is shown in the API's unit, miles (`2.32 mi`), with up to 2 decimals. The unit is configurable via `AppConstants.distanceUnit` (`DistanceUnit.miles` / `.kilometres`); `DistanceUnit.fromMiles` converts and `label(l10n)` gives the unit text. Time is `estimatedTimeTaken` (seconds) rounded to minutes; the actual `timeTaken` / `milesCovered` win only when above 0.

### 2026-12-14 — Maps route returns a DrivingRoute
`BaseMapsService.route` returns `DrivingRoute` (path, `distanceMeters`, `durationSeconds`; field mask adds `routes.distanceMeters,routes.duration`), matching the customer app. See the next entry for the time and distance fallback.

### 2026-12-14 — Ride time and distance fall back to the app's route
- Order, per value (known when > 0): API (`tripMinutes` / `tripMiles`) → pickup → drop-off driving route → hidden (`Ride.tripEstimate`). Hourly rides and rides without both ends never use the route.
- Ride Details / request reads the route the map already fetches (`RideRouteCubit.load`, now provided to the whole body by `RideRouteScope`; `RouteProgress` caches the route's length and time): no second request. Ride cards and the offer dialog show API values only. A failed route logs a warning, no toast.

### 2026-12-14 — On-trip status reads "Riding"
- `kTripOnTrip` is "Riding" (was "On ride", which read awkwardly). Key name unchanged.

### 2026-12-14 — Bordered vehicle photos: clip + border on top
- `AppIconBox` clips its content to its shape (`Clip.antiAlias`) and draws the border as a `foregroundDecoration`, so a vehicle photo never covers the rounded outline (customer driver-fixes #7). The `allXs` padding stays: it is wider than the corner curve's inset, so a `BoxFit.contain` image is never cut. Every bordered vehicle photo (trip rows, offer dialog, on-trip card) goes through `AppIconBox`.

### 2026-12-21 — `guardCall` catches every throw
Dio timeouts already fail correctly (`test/core/network/dio_timeout_test.dart`). But `guardCall` only caught `Exception`, so a parse `TypeError` escaped, the cubit stayed on `loading` and its `isLoading` guard blocked Retry (QA: endless loader). Non-`Exception` throws are now logged and returned as `DataFormatException`. Mirrored from the customer app.

### 2026-12-22 — The driver sees only their own amount
The only amount shown is `driverAmount` (`Ride.driverEarning`), and only on completed rides (History Completed tab, its Ride Details, Earnings): the API sets it once the ride is done. Offers, upcoming, active, cancelled and rejected rides show no amount, so the "Your earning" rows on the offer dialog and Ride Request were removed. The rider's fare and the "Fare Breakdown" section are never shown (still parsed and cached). No tip feature for now: `tipForDriver` is parsed but never shown or added to the amount. Plan: [driver_amount_plan.md](../plans/driver_amount_plan.md).
