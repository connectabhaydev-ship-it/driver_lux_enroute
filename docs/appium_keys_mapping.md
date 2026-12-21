# Appium Key Mapping

Generated 2026-12-21 from the widget-keys classes in `lib/core/widget_keys/` by `tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.

**295 keys** · 36 of them are key builders that end with an id (shown as `<id>`).

## How to use

- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. `auth_signIn_phoneField`.
- Find by key with the Appium Flutter integration driver: `{ using: 'key', value: 'auth_signIn_phoneField' }` (e.g. `driver.execute('flutter: waitForVisible', { locator: { using: 'key', value: '…' }, timeout: 10000 })`), or `find.byValueKey('…')` in Flutter tests.
- Dynamic keys end with an id from the data: a booking id, a vehicle id, a server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).
- Shared keys (`common_*`) appear on many screens. When one may be on screen more than once (media ⋮ button, document “change” link, item rows), find it as a descendant of the keyed card or page.

## New keys

Keys added, renamed or removed after the first rollout (2026-12-01), newest first. New keys also appear in their normal screen table below.

| Date | Change | Key | Feature | Screen | Widget (element) | Type | Action | Dart | File |
|---|---|---|---|---|---|---|---|---|---|
| 2026-12-21 | added | `auth_signUp_termsLink` | Auth | Sign up | "Terms and Conditions" link in the checkbox label | `Text` | tap | `AuthWidgetKeys.signUpTermsLink` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-21 | added | `auth_signUp_privacyLink` | Auth | Sign up | "Privacy Policy" link in the checkbox label | `Text` | tap | `AuthWidgetKeys.signUpPrivacyLink` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-21 | added | `rides_rideDetails_chatUnreadBadge` | Rides | Ride Details | Unread messages from the rider on the chat button | `ChatUnreadBadge` | read | `RidesWidgetKeys.detailsChatUnreadBadge` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-21 | added | `rides_activeRide_chatUnreadBadge` | Rides | Active Ride | Unread messages from the rider on the chat button | `ChatUnreadBadge` | read | `RidesWidgetKeys.activeChatUnreadBadge` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-15 | added | `common_map_recenterButton` | Common | Map focus button | Fit the map on its route / pins, only on a map that also shows the my location button | `MapFocusButton.recenter` | tap | `CommonWidgetKeys.mapRecenterButton` | `lib/core/widgets/maps/map_focus_button.dart` |
| 2026-12-15 | added | `common_bottomNav_logoButton` | Common | Bottom navigation | LUX logo, opens Ongoing Rides | `AppBottomNavBar` | tap | `CommonWidgetKeys.bottomNavLogoButton` | `lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart` |
| 2026-12-15 | added | `rides_ongoingRides_page` | Rides | Ongoing Rides | Page root | `Scaffold` | wait | `RidesWidgetKeys.ongoingPage` | `lib/features/rides/presentation/screens/ongoing_rides_screen.dart` |
| 2026-12-15 | added | `rides_ongoingRides_scrollView` | Rides | Ongoing Rides | Scrollable content | `CustomScrollView` | scroll | `RidesWidgetKeys.ongoingScrollView` | `lib/features/rides/presentation/screens/ongoing_rides_screen.dart` |
| 2026-12-15 | added | `rides_ongoingRides_emptyState` | Rides | Ongoing Rides | No ongoing rides | `AppEmptyState` | read | `RidesWidgetKeys.ongoingEmptyState` | `lib/features/rides/presentation/screens/ongoing_rides_screen.dart` |
| 2026-12-15 | added | `rides_ongoingRides_rideCard_<id>` | Rides | Ongoing Rides | Ride card by booking id, opens Active Ride | `RideSummaryCard` | tap, read | `RidesWidgetKeys.ongoingRideCard(String id)` | `lib/features/rides/presentation/screens/ongoing_rides_screen.dart` |
| 2026-12-14 | added | `rides_upcomingRides_statusLabel_<id>` | Rides | Upcoming Rides | Ride status by booking id | `AppStatusLabel` | read | `RidesWidgetKeys.statusLabel(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-14 | added | `rides_upcomingRides_overdueBadge_<id>` | Rides | Upcoming Rides | "Overdue" chip by booking id | `AppToneBadge` | read | `RidesWidgetKeys.overdueBadge(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-14 | added | `rides_rideDetails_overdueBadge` | Rides | Ride Details | "Overdue" chip | `AppToneBadge` | read | `RidesWidgetKeys.detailsOverdueBadge` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-14 | added | `rides_rideDetails_chatButton` | Rides | Ride Details | Chat with rider | `AppCircleButton` | tap | `RidesWidgetKeys.detailsChatButton` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-14 | added | `rides_rideDetails_callButton` | Rides | Ride Details | Call rider | `AppCircleButton` | tap | `RidesWidgetKeys.detailsCallButton` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-14 | added | `rides_rideDetails_bookedOnRow` | Rides | Ride Details | "Booked On: …" below the booking ID | `Text.rich` | read | `RidesWidgetKeys.detailsBookedOnRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-14 | added | `rides_rideDetails_airportCard` | Rides | Ride Details | Airport details | `AppSectionCard` | read | `RidesWidgetKeys.detailsAirportCard` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-14 | added | `rides_rideDetails_startAtText` | Rides | Ride Details | "You can start at 1:30 PM" under a disabled Go to Ride | `Text` | read | `RidesWidgetKeys.detailsStartAtText` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-14 | added | `rides_activeRide_startAtText` | Rides | Active Ride | "You can start at 1:30 PM" under a disabled Enroute | `Text` | read | `RidesWidgetKeys.activeStartAtText` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-14 | removed (booked hours moved into the date line) | `rides_rideDetails_hoursRow` | Rides | Ride Details |  |  |  |  | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-12 | added | `auth_signUp_photoErrorText` | Auth | Sign up | Missing photo error | `Text` | read | `AuthWidgetKeys.signUpPhotoErrorText` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-12 | added | `auth_signUp_termsErrorText` | Auth | Sign up | Terms not accepted error | `Text` | read | `AuthWidgetKeys.signUpTermsErrorText` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-12 | added | `earnings_earnings_totalEarningsLoading` | Earnings | Earnings | Total earnings loading dots | `LoadingDots` | read | `EarningsWidgetKeys.totalEarningsLoading` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-12 | added | `rides_activeRide_openInMapsButton` | Rides | Active Ride | Open directions in Google Maps | `AppCircleButton` | tap | `RidesWidgetKeys.activeOpenInMapsButton` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-11 | added | `common_pageNotFound_page` | Common | Page not found | Page not found root (unknown route) | `AppScaffold` | wait | `CommonWidgetKeys.pageNotFoundPage` | `lib/core/widgets/page_not_found_screen.dart` |
| 2026-12-11 | added | `common_pageNotFound_backButton` | Common | Page not found | "Go Back" / "Back to Home" | `AppButton` | tap | `CommonWidgetKeys.pageNotFoundBackButton` | `lib/core/widgets/page_not_found_screen.dart` |
| 2026-12-11 | added | `common_webPage_page` | Common | Web page | Web page root | `AppScaffold` | wait | `CommonWidgetKeys.webPagePage` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-11 | added | `common_webPage_webView` | Common | Web page | The page content | `WebViewWidget` | read | `CommonWidgetKeys.webPageView` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-11 | added | `common_webPage_errorState` | Common | Web page | Load error | `AppEmptyState` | read | `CommonWidgetKeys.webPageErrorState` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-11 | added | `common_webPage_retryButton` | Common | Web page | Retry after a load error | `AppButton` | tap | `CommonWidgetKeys.webPageRetryButton` | `lib/core/widgets/web_view/app_web_view_screen.dart` |
| 2026-12-11 | added | `common_imageViewer_page` | Common | Image viewer | Image viewer root | `Scaffold` | wait | `CommonWidgetKeys.imageViewerPage` | `lib/core/widgets/image_viewer/image_viewer_screen.dart` |
| 2026-12-11 | added | `common_imageViewer_image` | Common | Image viewer | The zoomable image | `InteractiveViewer` | pinch | `CommonWidgetKeys.imageViewerImage` | `lib/core/widgets/image_viewer/image_viewer_screen.dart` |
| 2026-12-11 | added | `chat_chat_imageMessage_<id>` | Chat | Chat | Photo in an image message by message id; opens the viewer | `UniversalImage` | tap | `ChatWidgetKeys.imageMessage(String id)` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-11 | added | `dashboard_onTrip_rideCard_<id>` | Dashboard | On-trip card | Floating ride card by booking id, opens Active Ride | `PressableContainer` | tap | `DashboardWidgetKeys.onTripCard(String id)` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `dashboard_onTrip_bookingType_<id>` | Dashboard | On-trip card | Booking type by booking id ("Pickup / Drop Off", "Hourly · 3 hours") | `AppToneBadge` | read | `DashboardWidgetKeys.onTripBookingType(String id)` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `dashboard_onTrip_route_<id>` | Dashboard | On-trip card | Addresses by booking id (pickup only on hourly rides) | `RouteStops` | read | `DashboardWidgetKeys.onTripRoute(String id)` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `dashboard_onTrip_carousel` | Dashboard | On-trip card | Swipeable cards when several rides are under way | `PageView` | scroll | `DashboardWidgetKeys.onTripCarousel` | `lib/features/dashboard/presentation/widgets/on_trip_cards.dart` |
| 2026-12-11 | added | `rides_upcomingRides_countdownText_<id>` | Rides | Upcoming Rides | Time left to answer by booking id | `Text` | read | `RidesWidgetKeys.requestCardCountdownText(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-11 | added | `rides_rideRequest_countdownText` | Rides | Ride Request (Ride Details, open offer) | Time left to answer | `Text` | read | `RidesWidgetKeys.requestCountdownText` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-11 | added | `rides_rideOffer_dialog` | Rides | Ride offer dialog | Dialog root | `RideOfferDialog` | wait | `RidesWidgetKeys.offerDialog` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_closeButton` | Rides | Ride offer dialog | Close | `AppCircleButton` | tap | `RidesWidgetKeys.offerCloseButton` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_dateTimeText` | Rides | Ride offer dialog | Pickup date and time | `Text` | read | `RidesWidgetKeys.offerDateTimeText` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_routeBox` | Rides | Ride offer dialog | Pickup and drop-off | `RouteCard` | read | `RidesWidgetKeys.offerRouteBox` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_earningRow` | Rides | Ride offer dialog | Your earning | `AppDetailRow` | read | `RidesWidgetKeys.offerEarningRow` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_vehicleRow` | Rides | Ride offer dialog | Vehicle, trip and fare | `RideVehicleRow` | read | `RidesWidgetKeys.offerVehicleRow` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_countdownText` | Rides | Ride offer dialog | Time left to answer | `Text` | read | `RidesWidgetKeys.offerCountdownText` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_rejectButton` | Rides | Ride offer dialog | Reject | `DeclineRideLink` | tap | `RidesWidgetKeys.offerRejectButton` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `rides_rideOffer_acceptButton` | Rides | Ride offer dialog | Accept | `AppButton` | tap | `RidesWidgetKeys.offerAcceptButton` | `lib/features/rides/presentation/widgets/ride_offer_dialog.dart` |
| 2026-12-11 | added | `settings_settings_privacyPolicyTile` | Settings | Settings | "Privacy Policy" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.privacyPolicyTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-11 | added | `settings_settings_refundPolicyTile` | Settings | Settings | "Refund Policy" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.refundPolicyTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-11 | added | `settings_settings_copyrightTile` | Settings | Settings | "Copyright" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.copyrightTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-11 | added | `settings_settings_helpTile` | Settings | Settings | "Help" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.helpTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-11 | removed (Upcoming Rides moved into History) | `common_bottomNav_tab_rides` | Common | Bottom navigation |  |  |  |  | `lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart` |
| 2026-12-11 | removed (History's Ongoing tab is now common_segmentedControl_option_upcoming) | `common_segmentedControl_option_ongoing` | Common | Segmented control |  |  |  |  | `lib/core/widgets/segmented/app_segmented_control.dart` |
| 2026-12-11 | removed (no status filter any more) | `earnings_earnings_selectedFilterText` | Earnings | Earnings |  |  |  |  | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-11 | removed (each week shows its own status) | `earnings_filterSheet_statusSegmented` | Earnings | Filter sheet |  |  |  |  | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-11 | removed (Earnings status buttons removed) | `common_segmentedControl_option_pending` | Earnings | Filter sheet |  |  |  |  | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-11 | removed (Earnings status buttons removed) | `common_segmentedControl_option_paid` | Earnings | Filter sheet |  |  |  |  | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-11 | removed (no All option; every week is always listed) | `common_segmentedControl_option_all` | Earnings | Filter sheet |  |  |  |  | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-11 | removed (Upcoming replaced Ongoing: rides_upcomingRides_scrollView) | `history_history_scrollView_ongoing` | History | History |  |  |  |  | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-11 | removed (Upcoming replaced Ongoing: rides_upcomingRides_emptyState) | `history_history_emptyState_ongoing` | History | History |  |  |  |  | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-11 | removed (now History's Upcoming tab: history_history_page) | `rides_upcomingRides_page` | Rides | Upcoming Rides |  |  |  |  | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-10 | added | `rides_rateRider_appBar` | Rides | Rate Rider | App bar (Rate your rider) | `AppAppBar` | read | `RidesWidgetKeys.rateAppBar` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `common_ratingBar_starButton_<star>` | Common | Rating bar | Star by its number (1–5) | `PressableContainer` | tap | `CommonWidgetKeys.ratingStar(int star)` | `lib/core/widgets/rating/app_rating_bar.dart` |
| 2026-12-09 | added | `chat_chat_page` | Chat | Chat | Page root | `Scaffold` | wait | `ChatWidgetKeys.page` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_appBar` | Chat | Chat | App bar: other person's name and subtitle | `AppAppBar` | read | `ChatWidgetKeys.appBar` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_messageList` | Chat | Chat | Message list | `ListView` | scroll | `ChatWidgetKeys.messageList` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_emptyState` | Chat | Chat | No conversations yet | `AppEmptyState` | read | `ChatWidgetKeys.emptyState` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_messageBubble_<id>` | Chat | Chat | Message bubble by message id | `ChatBubble` | read | `ChatWidgetKeys.messageBubble(String id)` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_retryLink_<id>` | Chat | Chat | Retry a failed message by message id | `PressableContainer` | tap | `ChatWidgetKeys.retryLink(String id)` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_messageField` | Chat | Chat | Message input | `CustomFormField` | type | `ChatWidgetKeys.messageField` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_attachButton` | Chat | Chat | Send a photo (camera or gallery) | `PressableContainer` | tap | `ChatWidgetKeys.attachButton` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_chat_sendButton` | Chat | Chat | Send message | `PressableContainer` | tap | `ChatWidgetKeys.sendButton` | `lib/features/chat/presentation/screens/chat_screen.dart` |
| 2026-12-09 | added | `chat_conversations_page` | Chat | Messages | Page root | `Scaffold` | wait | `ChatWidgetKeys.conversationsPage` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_searchField` | Chat | Messages | Search by name | `CustomFormField` | type | `ChatWidgetKeys.conversationsSearchField` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_list` | Chat | Messages | Conversation list | `CustomScrollView` | scroll | `ChatWidgetKeys.conversationsList` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_emptyState` | Chat | Messages | No conversations | `AppEmptyState` | read | `ChatWidgetKeys.conversationsEmptyState` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_tile_<id>` | Chat | Messages | Conversation row by conversation id | `ConversationTile` | tap, long-press | `ChatWidgetKeys.conversationTile(String id)` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_nameText_<id>` | Chat | Messages | Other person's name by conversation id | `Text` | read | `ChatWidgetKeys.conversationNameText(String id)` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_unreadBadge_<id>` | Chat | Messages | Unread count by conversation id | `ChatUnreadBadge` | read | `ChatWidgetKeys.conversationUnreadBadge(String id)` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_deleteDialog` | Chat | Messages | Delete chat confirmation | `AppDialog` | wait | `ChatWidgetKeys.deleteDialog` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `chat_conversations_deleteConfirmButton` | Chat | Messages | Confirm delete | `AppButton` | tap | `ChatWidgetKeys.deleteConfirmButton` | `lib/features/chat/presentation/screens/conversations_screen.dart` |
| 2026-12-09 | added | `history_history_tabsSegmented` | History | History | Upcoming / Completed / Cancelled tabs | `AppSegmentedControl` | tap | `HistoryWidgetKeys.tabsSegmented` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-09 | added | `history_history_scrollView_<tab>` | History | History | Ride list by tab (completed, cancelled) | `CustomScrollView` | scroll | `HistoryWidgetKeys.scrollView(String tab)` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-09 | added | `history_history_emptyState_<tab>` | History | History | No rides on a tab, by tab (completed, cancelled) | `AppEmptyState` | read | `HistoryWidgetKeys.emptyState(String tab)` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-09 | added | `history_history_rideCard_<id>` | History | History | Ride card by booking id | `RideSummaryCard` | read | `HistoryWidgetKeys.rideCard(String id)` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-09 | added | `history_history_statusLabel_<id>` | History | History | Ride status by booking id | `AppStatusLabel` | read | `HistoryWidgetKeys.statusLabel(String id)` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-09 | added | `history_history_amountText_<id>` | History | History | Ride's fare total by booking id | `Text` | read | `HistoryWidgetKeys.amountText(String id)` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-09 | added | `rides_upcomingRides_scrollView` | Rides | Upcoming Rides | Scrollable content | `CustomScrollView` | scroll | `RidesWidgetKeys.scrollView` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_upcomingRides_emptyState` | Rides | Upcoming Rides | No upcoming rides | `AppEmptyState` | read | `RidesWidgetKeys.emptyState` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_upcomingRides_rideCard_<id>` | Rides | Upcoming Rides | Ride card by booking id | `RideSummaryCard` | tap, read | `RidesWidgetKeys.rideCard(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_upcomingRides_viewDetailsLink_<id>` | Rides | Upcoming Rides | View ride details link by booking id | `AppTextLink` | tap | `RidesWidgetKeys.viewDetailsLink(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_upcomingRides_requestBadge_<id>` | Rides | Upcoming Rides | New request badge by booking id | `AppToneBadge` | read | `RidesWidgetKeys.requestBadge(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_upcomingRides_acceptButton_<id>` | Rides | Upcoming Rides | Accept request by booking id | `AppButton` | tap | `RidesWidgetKeys.acceptButton(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_upcomingRides_rejectButton_<id>` | Rides | Upcoming Rides | Reject request by booking id | `AppTextLink` | tap | `RidesWidgetKeys.rejectButton(String id)` | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-09 | added | `rides_rideDetails_page` | Rides | Ride Details | Page root | `Scaffold` | wait | `RidesWidgetKeys.detailsPage` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_map` | Rides | Ride Details | Route map | `RideRouteMap` | read | `RidesWidgetKeys.detailsMap` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_dateTimeText` | Rides | Ride Details | Pickup date and time | `Text` | read | `RidesWidgetKeys.detailsDateTimeText` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_statusLabel` | Rides | Ride Details | Ride status | `AppStatusLabel` | read | `RidesWidgetKeys.detailsStatusLabel` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_cancelledByRow` | Rides | Ride Details | Cancelled by | `AppDetailRow` | read | `RidesWidgetKeys.detailsCancelledByRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_cancelledAtRow` | Rides | Ride Details | Cancelled on / Rejected on | `AppDetailRow` | read | `RidesWidgetKeys.detailsCancelledAtRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_cancellationReasonRow` | Rides | Ride Details | Cancellation reason | `AppDetailRow` | read | `RidesWidgetKeys.detailsCancellationReasonRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_riderTile` | Rides | Ride Details | Rider | `RideRiderHeader` | read | `RidesWidgetKeys.detailsRiderTile` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_vehicleRow` | Rides | Ride Details | Vehicle | `Row` | read | `RidesWidgetKeys.detailsVehicleRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_routeBox` | Rides | Ride Details | Trip card (time, stops, note) | `RideTripCard` | read | `RidesWidgetKeys.detailsRouteBox` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_bookingIdRow` | Rides | Ride Details | Booking ID | `Text.rich` | read | `RidesWidgetKeys.detailsBookingIdRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_terminalRow` | Rides | Ride Details | Terminal number | `Text (trip card)` | read | `RidesWidgetKeys.detailsTerminalRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_flightNumberRow` | Rides | Ride Details | Flight number | `Text (trip card)` | read | `RidesWidgetKeys.detailsFlightNumberRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_meetAndGreetRow` | Rides | Ride Details | Meet & greet | `AppCheckbox` | read | `RidesWidgetKeys.detailsMeetAndGreetRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_meetAndGreetNameRow` | Rides | Ride Details | Meet & greet name | `Text (trip card)` | read | `RidesWidgetKeys.detailsMeetAndGreetNameRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_boosterSeatRow` | Rides | Ride Details | Kids booster seat | `AppCheckbox` | read | `RidesWidgetKeys.detailsBoosterSeatRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_notesText` | Rides | Ride Details | Notes | `Text` | read | `RidesWidgetKeys.detailsNotesText` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_fareSubtotalRow` | Rides | Ride Details | Fare subtotal | `AppDetailRow` | read | `RidesWidgetKeys.detailsFareSubtotalRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_fareTotalRow` | Rides | Ride Details | Fare total | `AppDetailRow` | read | `RidesWidgetKeys.detailsFareTotalRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_cancelRideButton` | Rides | Ride Details | Cancel Ride | `AppTextLink` | tap | `RidesWidgetKeys.detailsCancelRideButton` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_fareRow_<key>` | Rides | Ride Details | Fare line by fare key | `AppDetailRow` | read | `RidesWidgetKeys.detailsFareRow(String key)` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideDetails_goToRideButton` | Rides | Ride Details | Go to Ride (opens Active Ride) | `AppButton` | tap | `RidesWidgetKeys.detailsGoToRideButton` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_cancelRide_dialog` | Rides | Cancel ride dialog | Dialog root | `AppDialog` | wait | `RidesWidgetKeys.cancelDialog` | `lib/features/rides/presentation/widgets/cancel_ride_dialog.dart` |
| 2026-12-09 | added | `rides_cancelRide_confirmButton` | Rides | Cancel ride dialog | Yes, Cancel | `AppButton` | tap | `RidesWidgetKeys.cancelConfirmButton` | `lib/features/rides/presentation/widgets/cancel_ride_dialog.dart` |
| 2026-12-09 | added | `rides_rejectRide_dialog` | Rides | Reject ride dialog | Dialog root | `AppDialog` | wait | `RidesWidgetKeys.rejectDialog` | `lib/features/rides/presentation/widgets/cancel_ride_dialog.dart` |
| 2026-12-09 | added | `rides_rejectRide_confirmButton` | Rides | Reject ride dialog | Yes, Reject | `AppButton` | tap | `RidesWidgetKeys.rejectConfirmButton` | `lib/features/rides/presentation/widgets/cancel_ride_dialog.dart` |
| 2026-12-09 | added | `rides_rideRequest_page` | Rides | Ride Request (Ride Details, open offer) | Page root | `Scaffold` | wait | `RidesWidgetKeys.requestPage` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_map` | Rides | Ride Request (Ride Details, open offer) | Route map | `RideRouteMap` | read | `RidesWidgetKeys.requestMap` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_dateTimeText` | Rides | Ride Request (Ride Details, open offer) | Pickup date & time | `Text` | read | `RidesWidgetKeys.requestDateTimeText` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_earningRow` | Rides | Ride Request (Ride Details, open offer) | Driver's earning | `AppDetailRow` | read | `RidesWidgetKeys.requestEarningRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_riderTile` | Rides | Ride Request (Ride Details, open offer) | Rider | `RideRiderHeader` | read | `RidesWidgetKeys.requestRiderTile` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_vehicleRow` | Rides | Ride Request (Ride Details, open offer) | Vehicle and fare | `RideVehicleRow` | read | `RidesWidgetKeys.requestVehicleRow` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_routeBox` | Rides | Ride Request (Ride Details, open offer) | Trip card (time, stops, note) | `RideTripCard` | read | `RidesWidgetKeys.requestRouteBox` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_noteText` | Rides | Ride Request (Ride Details, open offer) | Rider's note | `Text` | read | `RidesWidgetKeys.requestNoteText` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_boosterSeatCheckbox` | Rides | Ride Request (Ride Details, open offer) | Kids booster seat | `AppCheckbox` | read | `RidesWidgetKeys.requestBoosterSeatCheckbox` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_acceptButton` | Rides | Ride Request (Ride Details, open offer) | Accept | `AppButton` | tap | `RidesWidgetKeys.requestAcceptButton` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_rideRequest_rejectLink` | Rides | Ride Request (Ride Details, open offer) | Reject | `AppTextLink` | tap | `RidesWidgetKeys.requestRejectLink` | `lib/features/rides/presentation/screens/ride_details_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_page` | Rides | Active Ride | Page root | `Scaffold` | wait | `RidesWidgetKeys.activePage` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_map` | Rides | Active Ride | Map with route and driver position | `AppMap` | read | `RidesWidgetKeys.activeMap` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_titleText` | Rides | Active Ride | Ride type title | `Text` | read | `RidesWidgetKeys.activeTitleText` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_riderHeader` | Rides | Active Ride | Rider photo, name and rating | `RideRiderHeader` | read | `RidesWidgetKeys.activeRiderHeader` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_chatButton` | Rides | Active Ride | Chat with rider | `AppCircleButton` | tap | `RidesWidgetKeys.activeChatButton` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_callButton` | Rides | Active Ride | Call rider | `AppCircleButton` | tap | `RidesWidgetKeys.activeCallButton` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_bookingIdText` | Rides | Active Ride | Booking ID | `Text` | read | `RidesWidgetKeys.activeBookingIdText` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_bookedOnText` | Rides | Active Ride | Booked on | `Text` | read | `RidesWidgetKeys.activeBookedOnText` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_pickupTimeRow` | Rides | Active Ride | Pickup time | `AppDetailRow` | read | `RidesWidgetKeys.activePickupTimeRow` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_routeBox` | Rides | Active Ride | Pickup and drop-off | `RouteCard` | read | `RidesWidgetKeys.activeRouteBox` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_stepButton` | Rides | Active Ride | Next step (Enroute / Arrived / Start Ride / Complete Ride) | `AppButton` | tap, read | `RidesWidgetKeys.activeStepButton` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_activeRide_cancelLink` | Rides | Active Ride | Cancel ride | `AppTextLink` | tap | `RidesWidgetKeys.activeCancelLink` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_completeTrip_dialog` | Rides | Complete trip dialog | Dialog root | `AppDialog` | wait | `RidesWidgetKeys.completeTripDialog` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_completeTrip_confirmButton` | Rides | Complete trip dialog | Yes, Complete | `AppButton` | tap | `RidesWidgetKeys.completeTripConfirmButton` | `lib/features/rides/presentation/screens/active_ride_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_page` | Rides | Rate Rider | Page root | `Scaffold` | wait | `RidesWidgetKeys.ratePage` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_skipLink` | Rides | Rate Rider | Skip | `AppTextLink` | tap | `RidesWidgetKeys.rateSkipLink` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_titleText` | Rides | Rate Rider | Your ride is complete! | `Text` | read | `RidesWidgetKeys.rateTitleText` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_bookedOnText` | Rides | Rate Rider | Booked on | `Text` | read | `RidesWidgetKeys.rateBookedOnText` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_ratingBar` | Rides | Rate Rider | Stars | `AppRatingBar` | tap | `RidesWidgetKeys.rateRatingBar` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_riderHeader` | Rides | Rate Rider | Rider photo, name and rating | `RideRiderHeader` | read | `RidesWidgetKeys.rateRiderHeader` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_remarksField` | Rides | Rate Rider | Feedback | `CustomFormField` | type | `RidesWidgetKeys.rateRemarksField` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `rides_rateRider_submitButton` | Rides | Rate Rider | Submit | `AppButton` | tap | `RidesWidgetKeys.rateSubmitButton` | `lib/features/rides/presentation/screens/rate_rider_screen.dart` |
| 2026-12-09 | added | `settings_settings_messagesTile` | Settings | Settings | "Messages" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.messagesTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-09 | added | `settings_settings_messagesUnreadBadge` | Settings | Settings | Unread chats count on "Messages" | `ChatUnreadBadge` | read | `SettingsWidgetKeys.messagesUnreadBadge` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-09 | removed (cancel moved to Ride Details) | `rides_upcomingRides_cancelLink_<id>` | Rides | Upcoming Rides |  |  |  |  | `lib/features/rides/presentation/widgets/upcoming_rides_list.dart` |
| 2026-12-08 | added | `auth_signUp_photoImage` | Auth | Sign up | Profile photo (edit badge: CommonWidgetKeys.avatarEditButton) | `AppAvatar` | read | `AuthWidgetKeys.signUpPhotoImage` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_vehicleNameField` | Auth | Vehicle details (sign-up step 3) | Vehicle name (model) | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsVehicleNameField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_documentDeleteButton_<name>` | Auth | Vehicle details (sign-up step 3) | Remove button on a filled image card, shown after tapping it (same documents as the card) | `PressableContainer` | tap | `AuthWidgetKeys.vehicleDetailsDocumentDeleteButton( DriverDocument document, )` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_expiryField_<name>` | Auth | Vehicle details (sign-up step 3) | Expiry date per document (drivingLicense / vehicleRegistrationImage / insuranceImage) | `AppSelectField` | tap | `AuthWidgetKeys.vehicleDetailsExpiryField(DriverDocument document)` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_airportPermitCheckbox` | Auth | Vehicle details (sign-up step 3) | "I have an airport permit" | `AppCheckbox` | tap | `AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_registrationNumberField` | Auth | Vehicle details (sign-up step 3) | VIN number | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsRegistrationNumberField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `auth_vehicleDetails_saveButton` | Auth | Vehicle details (sign-up step 3) | "Save Changes" (Settings → Vehicle Details) | `AppButton` | tap | `AuthWidgetKeys.vehicleDetailsSaveButton` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-08 | added | `dashboard_shell_page` | Dashboard | Dashboard shell | Page root | `Scaffold` | wait | `DashboardWidgetKeys.page` | `lib/features/dashboard/presentation/screens/dashboard_shell.dart` |
| 2026-12-08 | added | `earnings_earnings_page` | Earnings | Earnings | Page root | `Scaffold` | wait | `EarningsWidgetKeys.page` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_filterButton` | Earnings | Earnings | Filter action (opens the filter sheet) | `AppTextLink` | tap | `EarningsWidgetKeys.filterButton` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_scrollView` | Earnings | Earnings | Scrollable content | `CustomScrollView` | scroll | `EarningsWidgetKeys.scrollView` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_totalEarningsText` | Earnings | Earnings | Total earnings amount | `Text` | read | `EarningsWidgetKeys.totalEarningsText` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_latestTransactionsTitle` | Earnings | Earnings | "Latest Transactions" title (latest week with rides only) | `Text` | read | `EarningsWidgetKeys.latestTransactionsTitle` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_weekSummary` | Earnings | Earnings | Selected week (opens the filter sheet) | `EarningsWeekSummary` | tap | `EarningsWidgetKeys.weekSummary` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_selectedWeekText` | Earnings | Earnings | Selected week's dates | `Text` | read | `EarningsWidgetKeys.selectedWeekText` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_weekStatusBadge` | Earnings | Earnings | Selected week's payout status (Paid / Pending) | `AppStatusLabel` | read | `EarningsWidgetKeys.weekStatusBadge` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_emptyState` | Earnings | Earnings | No transactions yet | `AppEmptyState` | read | `EarningsWidgetKeys.emptyState` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_transactionCard_<id>` | Earnings | Earnings | Transaction card by booking id | `EarningsTransactionCard` | read | `EarningsWidgetKeys.transactionCard(String id)` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_earnings_transactionAmountText_<id>` | Earnings | Earnings | Transaction amount by booking id | `Text` | read | `EarningsWidgetKeys.transactionAmountText(String id)` | `lib/features/earnings/presentation/screens/earnings_screen.dart` |
| 2026-12-08 | added | `earnings_filterSheet_sheet` | Earnings | Filter sheet | Sheet root | `EarningsFilterSheet` | wait | `EarningsWidgetKeys.filterSheet` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_clearFiltersButton` | Earnings | Filter sheet | "Latest week" (only on an older week) | `AppTextLink` | tap | `EarningsWidgetKeys.clearFiltersButton` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_weekList` | Earnings | Filter sheet | Week chips row (scrolls horizontally) | `SingleChildScrollView` | scroll | `EarningsWidgetKeys.weekList` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_weekChip_<week>` | Earnings | Filter sheet | Week chip by weekString | `AppChip` | tap | `EarningsWidgetKeys.weekChip(String week)` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_applyFiltersButton` | Earnings | Filter sheet | "Show earnings" | `AppButton` | tap | `EarningsWidgetKeys.applyFiltersButton` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `earnings_filterSheet_noWeeksText` | Earnings | Filter sheet | "No weeks yet" | `Text` | read | `EarningsWidgetKeys.noWeeksText` | `lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart` |
| 2026-12-08 | added | `history_history_page` | History | History | Page root | `Scaffold` | wait | `HistoryWidgetKeys.page` | `lib/features/history/presentation/screens/history_screen.dart` |
| 2026-12-08 | added | `settings_settings_page` | Settings | Settings | Page root | `Scaffold` | wait | `SettingsWidgetKeys.page` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_scrollView` | Settings | Settings | Scrollable menu | `SingleChildScrollView` | swipe | `SettingsWidgetKeys.scrollView` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_avatarImage` | Settings | Settings | Driver photo | `SettingsHeader` | read | `SettingsWidgetKeys.avatarImage` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_nameText` | Settings | Settings | Driver's full name | `Text` | read | `SettingsWidgetKeys.nameText` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_emailText` | Settings | Settings | Driver's email | `Text` | read | `SettingsWidgetKeys.emailText` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_driverDetailsTile` | Settings | Settings | "Driver Details" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.driverDetailsTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_vehicleDetailsTile` | Settings | Settings | "Vehicle Details" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.vehicleDetailsTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_changePasswordTile` | Settings | Settings | "Change Password" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.changePasswordTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_disclaimerTile` | Settings | Settings | "Disclaimer" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.disclaimerTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_termsTile` | Settings | Settings | "Terms and Conditions" row | `SettingsMenuTile` | tap | `SettingsWidgetKeys.termsTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_deleteAccountTile` | Settings | Settings | "Delete Account" row, opens the confirm dialog | `SettingsMenuTile` | tap | `SettingsWidgetKeys.deleteAccountTile` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_settings_logoutButton` | Settings | Settings | "Logout" row, opens the confirm dialog | `SettingsMenuTile` | tap | `SettingsWidgetKeys.logoutButton` | `lib/features/settings/presentation/screens/settings_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_page` | Settings | Driver Details | Page root (view mode) | `Scaffold` | wait | `SettingsWidgetKeys.driverDetailsPage` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_editButton` | Settings | Driver Details | "Edit" action (view mode) | `AppTextLink` | tap | `SettingsWidgetKeys.driverDetailsEditButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_photoImage` | Settings | Driver Details | Driver photo (both modes) | `AppAvatar` | read | `SettingsWidgetKeys.driverDetailsPhotoImage` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_nameField` | Settings | Driver Details | Full name (both modes; editable in edit mode) | `NameField` | type | `SettingsWidgetKeys.driverDetailsNameField` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_emailField` | Settings | Driver Details | Email (both modes) | `EmailField` | read | `SettingsWidgetKeys.driverDetailsEmailField` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_driverDetails_phoneField` | Settings | Driver Details | Phone number (both modes) | `PhoneField` | read | `SettingsWidgetKeys.driverDetailsPhoneField` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_page` | Settings | Driver Details | Page root (edit mode) | `Scaffold` | wait | `SettingsWidgetKeys.editDriverDetailsPage` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_saveButton` | Settings | Driver Details | "Save Changes" button (edit mode) | `AppButton` | tap | `SettingsWidgetKeys.editDriverDetailsSaveButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_emailChangeButton` | Settings | Driver Details | "Change" link in the email field (edit mode) | `FieldSuffixLink` | tap | `SettingsWidgetKeys.editDriverDetailsEmailChangeButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_editDriverDetails_phoneChangeButton` | Settings | Driver Details | "Change" link in the phone field (edit mode) | `FieldSuffixLink` | tap | `SettingsWidgetKeys.editDriverDetailsPhoneChangeButton` | `lib/features/settings/presentation/screens/driver_details_screen.dart` |
| 2026-12-08 | added | `settings_changeContact_dialog` | Settings | Change Contact Dialog | Dialog root (change email / phone) | `AppDialogFrame` | wait | `SettingsWidgetKeys.changeContactDialog` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_closeButton` | Settings | Change Contact Dialog | Close (✕) button | `AppCircleButton.close` | tap | `SettingsWidgetKeys.changeContactCloseButton` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_emailField` | Settings | Change Contact Dialog | New email | `EmailField` | type | `SettingsWidgetKeys.changeContactEmailField` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_phoneField` | Settings | Change Contact Dialog | New phone number | `PhoneField` | type | `SettingsWidgetKeys.changeContactPhoneField` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_sendCodeButton` | Settings | Change Contact Dialog | "Send Code" (email / phone) | `AppButton` | tap | `SettingsWidgetKeys.changeContactSendCodeButton` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_otpField` | Settings | Change Contact Dialog | Code sent to the new email / number | `OtpField` | type | `SettingsWidgetKeys.changeContactOtpField` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_verifyButton` | Settings | Change Contact Dialog | "Verify" (saves the new email / number) | `AppButton` | tap | `SettingsWidgetKeys.changeContactVerifyButton` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changeContact_editNumberLink` | Settings | Change Contact Dialog | "Edit email" / "Edit number" (back to the value step) | `AppTextLink` | tap | `SettingsWidgetKeys.changeContactEditNumberLink` | `lib/features/settings/presentation/widgets/change_contact_dialog.dart` |
| 2026-12-08 | added | `settings_changePassword_page` | Settings | Change Password | Page root | `Scaffold` | wait | `SettingsWidgetKeys.changePasswordPage` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_currentField` | Settings | Change Password | Current password | `PasswordField` | type | `SettingsWidgetKeys.changePasswordCurrentField` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_currentToggle` | Settings | Change Password | Current password show / hide toggle | `PressableContainer` | tap | `SettingsWidgetKeys.changePasswordCurrentToggle` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_newField` | Settings | Change Password | New password | `PasswordField` | type | `SettingsWidgetKeys.changePasswordNewField` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_newToggle` | Settings | Change Password | New password show / hide toggle | `PressableContainer` | tap | `SettingsWidgetKeys.changePasswordNewToggle` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_confirmField` | Settings | Change Password | Confirm new password | `PasswordField` | type | `SettingsWidgetKeys.changePasswordConfirmField` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_confirmToggle` | Settings | Change Password | Confirm new password show / hide toggle | `PressableContainer` | tap | `SettingsWidgetKeys.changePasswordConfirmToggle` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-08 | added | `settings_changePassword_saveButton` | Settings | Change Password | "Save Changes" | `AppButton` | tap | `SettingsWidgetKeys.changePasswordSaveButton` | `lib/features/settings/presentation/screens/change_password_screen.dart` |
| 2026-12-04 | added | `auth_welcome_page` | Auth | Welcome | Page root | `Scaffold` | wait | `AuthWidgetKeys.welcomePage` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_taglineText` | Auth | Welcome | Tagline under the logo | `Text` | read | `AuthWidgetKeys.welcomeTaglineText` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_emailButton` | Auth | Welcome | "Continue with email" | `AppButton` | tap | `AuthWidgetKeys.welcomeEmailButton` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_appleButton` | Auth | Welcome | "Continue with Apple" | `AppButton` | tap | `AuthWidgetKeys.welcomeAppleButton` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_googleButton` | Auth | Welcome | "Continue with Google" | `AppButton` | tap | `AuthWidgetKeys.welcomeGoogleButton` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_welcome_signUpLink` | Auth | Welcome | "Sign Up" link | `AppTextLink` | tap | `AuthWidgetKeys.welcomeSignUpLink` | `lib/features/auth/presentation/screens/welcome_screen.dart` |
| 2026-12-04 | added | `auth_login_page` | Auth | Login | Page root | `Scaffold` | wait | `AuthWidgetKeys.loginPage` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_emailField` | Auth | Login | Email | `EmailField` | type | `AuthWidgetKeys.loginEmailField` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_passwordField` | Auth | Login | Password | `PasswordField` | type | `AuthWidgetKeys.loginPasswordField` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_forgotPasswordLink` | Auth | Login | "Forgot password?" | `AppTextLink` | tap | `AuthWidgetKeys.loginForgotPasswordLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_loginButton` | Auth | Login | "Login" | `AppButton` | tap | `AuthWidgetKeys.loginButton` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_login_signUpLink` | Auth | Login | "Sign Up" link | `AppTextLink` | tap | `AuthWidgetKeys.loginSignUpLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_legal_termsLink` | Auth | Login | "Terms and Conditions" | `AppTextLink` | tap | `AuthWidgetKeys.termsLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_legal_privacyLink` | Auth | Login | "Privacy Policy" | `AppTextLink` | tap | `AuthWidgetKeys.privacyLink` | `lib/features/auth/presentation/screens/login_screen.dart` |
| 2026-12-04 | added | `auth_signUp_page` | Auth | Sign up | Page root | `Scaffold` | wait | `AuthWidgetKeys.signUpPage` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_fullNameField` | Auth | Sign up | Full name | `CustomFormField` | type | `AuthWidgetKeys.signUpFullNameField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_emailField` | Auth | Sign up | Email | `EmailField` | type | `AuthWidgetKeys.signUpEmailField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_phoneField` | Auth | Sign up | Phone number | `PhoneField` | type | `AuthWidgetKeys.signUpPhoneField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_passwordField` | Auth | Sign up | Password | `PasswordField` | type | `AuthWidgetKeys.signUpPasswordField` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_termsCheckbox` | Auth | Sign up | Accept terms | `AppCheckbox` | tap | `AuthWidgetKeys.signUpTermsCheckbox` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_createAccountButton` | Auth | Sign up | "Create Account" | `AppButton` | tap | `AuthWidgetKeys.signUpCreateAccountButton` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_signUp_loginLink` | Auth | Sign up | "Log in" link | `AppTextLink` | tap | `AuthWidgetKeys.signUpLoginLink` | `lib/features/auth/presentation/screens/sign_up_screen.dart` |
| 2026-12-04 | added | `auth_verifyOtp_page` | Auth | Verify code (sign-up + reset) | Page root | `Scaffold` | wait | `AuthWidgetKeys.verifyOtpPage` | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| 2026-12-04 | added | `auth_verifyOtp_verifyButton` | Auth | Verify code (sign-up + reset) | "Verify" | `AppButton` | tap | `AuthWidgetKeys.verifyOtpVerifyButton` | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| 2026-12-04 | added | `auth_verifyOtp_changeLink` | Auth | Verify code (sign-up + reset) | "Change email" / "Change phone number" | `AppTextLink` | tap | `AuthWidgetKeys.verifyOtpChangeLink` | `lib/features/auth/presentation/screens/verify_otp_screen.dart` |
| 2026-12-04 | added | `auth_forgotPassword_page` | Auth | Forgot password | Page root | `Scaffold` | wait | `AuthWidgetKeys.forgotPasswordPage` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-04 | added | `auth_forgotPassword_sendButton` | Auth | Forgot password | "Send Verification Code" | `AppButton` | tap | `AuthWidgetKeys.forgotPasswordSendButton` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_page` | Auth | Reset password | Page root | `Scaffold` | wait | `AuthWidgetKeys.resetPasswordPage` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_passwordField` | Auth | Reset password | New password | `PasswordField` | type | `AuthWidgetKeys.resetPasswordField` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_confirmField` | Auth | Reset password | Confirm password | `PasswordField.confirm` | type | `AuthWidgetKeys.resetPasswordConfirmField` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_resetPassword_resetButton` | Auth | Reset password | "Reset Password" | `AppButton` | tap | `AuthWidgetKeys.resetPasswordButton` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_page` | Auth | Vehicle details (sign-up step 3) | Page root | `Scaffold` | wait | `AuthWidgetKeys.vehicleDetailsPage` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_vehicleTypeField` | Auth | Vehicle details (sign-up step 3) | Vehicle type | `AppSelectField` | tap | `AuthWidgetKeys.vehicleDetailsVehicleTypeField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_vehicleTypeOption_<name>` | Auth | Vehicle details (sign-up step 3) | Vehicle type option in the sheet (sedan / suv / businessSuv / firstClass) | `AppOptionSheet row` | tap | `AuthWidgetKeys.vehicleDetailsVehicleTypeOption(VehicleType type)` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_vehicleMakeField` | Auth | Vehicle details (sign-up step 3) | Vehicle make | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsVehicleMakeField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_documentTile_<name>` | Auth | Vehicle details (sign-up step 3) | Image card per document (vehicleImage / drivingLicense / vehicleRegistrationImage / insuranceImage / tcpCertificate / idCardInsurance / vehicleInspection / airportImage) | `AppImageUploadTile` | tap | `AuthWidgetKeys.vehicleDetailsDocumentTile(DriverDocument document)` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_plateNumberField` | Auth | Vehicle details (sign-up step 3) | Plate number | `CustomFormField` | type | `AuthWidgetKeys.vehicleDetailsPlateNumberField` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_vehicleDetails_continueButton` | Auth | Vehicle details (sign-up step 3) | "Continue" | `AppButton` | tap | `AuthWidgetKeys.vehicleDetailsContinueButton` | `lib/features/auth/presentation/screens/vehicle_details_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_page` | Auth | Sign-up completed | Page root | `Scaffold` | wait | `AuthWidgetKeys.signUpCompletedPage` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_titleText` | Auth | Sign-up completed | "Sign up completed successfully" | `Text` | read | `AuthWidgetKeys.signUpCompletedTitleText` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_messageText` | Auth | Sign-up completed | Pending-review message | `Text` | read | `AuthWidgetKeys.signUpCompletedMessageText` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-04 | added | `auth_signUpCompleted_goHomeButton` | Auth | Sign-up completed | "Back to login" | `AppButton` | tap | `AuthWidgetKeys.signUpCompletedGoHomeButton` | `lib/features/auth/presentation/screens/sign_up_completed_screen.dart` |
| 2026-12-03 | added | `common_map_focusButton` | Common | Map focus button | Centre the map on my location, or on the whole trip (Ride Details, Active Ride) | `MapFocusButton` | tap | `CommonWidgetKeys.mapFocusButton` | `lib/core/widgets/maps/map_focus_button.dart` |
| 2026-12-03 | added | `common_optionSheet_page` | Common | Option sheet | Sheet root (title + options; a screen passes each option's key) | `AppOptionSheet` | wait | `CommonWidgetKeys.optionSheet` | `lib/core/widgets/bottom_sheets/app_option_sheet.dart` |
| 2026-12-03 | added | `common_optionSheet_titleText` | Common | Option sheet | Sheet title | `Text` | read | `CommonWidgetKeys.optionSheetTitle` | `lib/core/widgets/bottom_sheets/app_option_sheet.dart` |
| 2026-12-03 | added | `common_draggableSheet_page` | Common | Draggable sheet | Sheet over a map (large handle; drag to resize) | `AppDraggableSheet` | swipe | `CommonWidgetKeys.draggableSheet` | `lib/core/widgets/bottom_sheets/app_draggable_sheet.dart` |
| 2026-12-03 | added | `common_updateAvailable_page` | Common | Update available | Update available dialog root | `AppDialog` | wait | `CommonWidgetKeys.updateAvailableDialog` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `common_updateAvailable_updateNowButton` | Common | Update available | "Update Now" button | `AppButton` | tap | `CommonWidgetKeys.updateAvailableUpdateNowButton` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-03 | added | `common_updateAvailable_updateLaterButton` | Common | Update available | "Update Later" link | `PressableContainer` | tap | `CommonWidgetKeys.updateAvailableUpdateLaterButton` | `lib/core/widgets/dialogs/update_available_dialog.dart` |
| 2026-12-02 | added | `common_moreMenu_moreButton` | Common | More menu | ⋮ button (default; a screen passes its own) | `AppMoreMenu` | tap | `CommonWidgetKeys.moreButton` | `lib/core/widgets/dropdowns/app_more_menu.dart` |
| 2026-12-02 | added | `common_dialog_secondaryButton` | Common | Confirmation dialog | Second button ("Choose from Gallery") | `AppButton` | tap | `CommonWidgetKeys.dialogSecondaryButton` | `lib/core/widgets/dialogs/app_dialog.dart` |
| 2026-12-02 | added | `common_loadingOverlay_page` | Common | Loading overlay | Blocking loading overlay | `AppLoadingOverlay` | wait | `CommonWidgetKeys.loadingOverlay` | `lib/core/widgets/dialogs/app_loading_overlay.dart` |
| 2026-12-02 | added | `common_calendar_monthText` | Common | Calendar | "July 2025" month title | `Text` | read | `CommonWidgetKeys.calendarMonthText` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_previousMonthButton` | Common | Calendar | ‹ previous month | `PressableContainer` | tap | `CommonWidgetKeys.calendarPreviousMonthButton` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_nextMonthButton` | Common | Calendar | › next month | `PressableContainer` | tap | `CommonWidgetKeys.calendarNextMonthButton` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_calendar_day_<yyyy-MM-dd>` | Common | Calendar | Day of the shown month by date (yyyy-MM-dd) | `PressableContainer` | tap | `CommonWidgetKeys.calendarDay(String id)` | `lib/core/widgets/calendar/app_calendar.dart` |
| 2026-12-02 | added | `common_phoneField_countryCodeButton` | Common | Phone field | Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | `PressableContainer` | tap | `CommonWidgetKeys.phoneFieldCountryCodeButton` | `lib/core/widgets/text_fields/phone_field.dart` |
| 2026-12-02 | added | `common_countryPicker_page` | Common | Country picker | Country picker sheet root | `Column` | wait | `CommonWidgetKeys.countryPickerSheet` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_countryPicker_searchField` | Common | Country picker | Search by name or dial code | `CustomFormField` | type | `CommonWidgetKeys.countryPickerSearchField` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_countryPicker_item_<isoCode>` | Common | Country picker | Country row by ISO code (e.g. US) | `PressableContainer` | tap | `CommonWidgetKeys.countryPickerItem(String isoCode)` | `lib/core/widgets/bottom_sheets/country_picker_sheet.dart` |
| 2026-12-02 | added | `common_imageSource_page` | Common | Image source picker | Image source dialog root | `AppDialog` | wait | `CommonWidgetKeys.imageSourceDialog` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | added | `common_imageSource_cameraTile` | Common | Image source picker | "Take Photo" option | `AppButton` | tap | `CommonWidgetKeys.imageSourceCameraButton` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | added | `common_imageSource_galleryTile` | Common | Image source picker | "Choose from Gallery" option | `AppButton` | tap | `CommonWidgetKeys.imageSourceGalleryButton` | `lib/core/widgets/dialogs/image_source_dialog.dart` |
| 2026-12-02 | renamed from auth_forgotPassword_emailField | `auth_forgotPassword_phoneField` | Auth | Forgot password | Phone number | `PhoneField` | type | `AuthWidgetKeys.forgotPasswordPhoneField` | `lib/features/auth/presentation/screens/forgot_password_screen.dart` |
| 2026-12-02 | added | `auth_resetPassword_passwordToggle` | Auth | Reset password | New password show / hide toggle | `PressableContainer` | tap | `AuthWidgetKeys.resetPasswordToggle` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-02 | added | `auth_resetPassword_confirmToggle` | Auth | Reset password | Confirm password show / hide toggle | `PressableContainer` | tap | `AuthWidgetKeys.resetPasswordConfirmToggle` | `lib/features/auth/presentation/screens/reset_password_screen.dart` |
| 2026-12-01 | added | `common_toast_page` | Common | Toast | Toast card root (swipe to dismiss, hold to pause) | `AppToast` | wait | `CommonWidgetKeys.toast` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_titleText` | Common | Toast | Title (or the message when there is no title) | `Text` | read | `CommonWidgetKeys.toastTitle` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_messageText` | Common | Toast | Message under the title | `Text` | read | `CommonWidgetKeys.toastMessage` | `lib/core/widgets/status/app_toast.dart` |
| 2026-12-01 | added | `common_toast_closeButton` | Common | Toast | Close (✕) | `IconButton` | tap | `CommonWidgetKeys.toastCloseButton` | `lib/core/widgets/status/app_toast.dart` |

## Common

### Avatar

`lib/core/widgets/avatar/app_avatar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Edit-photo badge | `PressableContainer` | tap | `common_avatar_editButton` | `CommonWidgetKeys.avatarEditButton` |

### Shared buttons

`lib/core/widgets/buttons/app_circle_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Back button (default; a screen with two passes its own) | `AppCircleButton.back` | tap | `common_shared_backButton` | `CommonWidgetKeys.backButton` |
| Close (✕) button of dialogs and sheets | `AppCircleButton.close` | tap | `common_shared_closeButton` | `CommonWidgetKeys.closeButton` |

### Map focus button

`lib/core/widgets/maps/map_focus_button.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Centre the map on my location, or on the whole trip (Ride Details, Active Ride) | `MapFocusButton` | tap | `common_map_focusButton` | `CommonWidgetKeys.mapFocusButton` |
| Fit the map on its route / pins, only on a map that also shows the my location button | `MapFocusButton.recenter` | tap | `common_map_recenterButton` | `CommonWidgetKeys.mapRecenterButton` |

### More menu

`lib/core/widgets/dropdowns/app_more_menu.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| ⋮ button (default; a screen passes its own) | `AppMoreMenu` | tap | `common_moreMenu_moreButton` | `CommonWidgetKeys.moreButton` |

### Option sheet

`lib/core/widgets/bottom_sheets/app_option_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root (title + options; a screen passes each option's key) | `AppOptionSheet` | wait | `common_optionSheet_page` | `CommonWidgetKeys.optionSheet` |
| Sheet title | `Text` | read | `common_optionSheet_titleText` | `CommonWidgetKeys.optionSheetTitle` |

### Draggable sheet

`lib/core/widgets/bottom_sheets/app_draggable_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet over a map (large handle; drag to resize) | `AppDraggableSheet` | swipe | `common_draggableSheet_page` | `CommonWidgetKeys.draggableSheet` |

### Toast

`lib/core/widgets/status/app_toast.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Toast card root (swipe to dismiss, hold to pause) | `AppToast` | wait | `common_toast_page` | `CommonWidgetKeys.toast` |
| Title (or the message when there is no title) | `Text` | read | `common_toast_titleText` | `CommonWidgetKeys.toastTitle` |
| Message under the title | `Text` | read | `common_toast_messageText` | `CommonWidgetKeys.toastMessage` |
| Close (✕) | `IconButton` | tap | `common_toast_closeButton` | `CommonWidgetKeys.toastCloseButton` |

### Confirmation dialog

`lib/core/widgets/dialogs/app_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog card root | `AppDialog` | wait | `common_dialog_page` | `CommonWidgetKeys.dialog` |
| Title | `Text` | read | `common_dialog_titleText` | `CommonWidgetKeys.dialogTitle` |
| Main action ("Yes, Cancel", "Logout") | `AppButton` | tap | `common_dialog_confirmButton` | `CommonWidgetKeys.dialogConfirmButton` |
| Secondary text action ("Cancel") | `PressableContainer` | tap | `common_dialog_cancelButton` | `CommonWidgetKeys.dialogCancelButton` |
| Second button ("Choose from Gallery") | `AppButton` | tap | `common_dialog_secondaryButton` | `CommonWidgetKeys.dialogSecondaryButton` |

### Bottom navigation

`lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Tab by id (the `AppNavItem.id`) | `AppBottomNavBar` | tap | `common_bottomNav_tab_<id>` | `CommonWidgetKeys.bottomNavTab(String id)` |
| LUX logo, opens Ongoing Rides | `AppBottomNavBar` | tap | `common_bottomNav_logoButton` | `CommonWidgetKeys.bottomNavLogoButton` |

### Segmented control

`lib/core/widgets/segmented/app_segmented_control.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| One option ("Upcoming", "Past", "Pickup / Drop Off") by its id | `AppSegmentedControl` | tap | `common_segmentedControl_option_<id>` | `CommonWidgetKeys.segment(String id)` |

### Resend code timer

`lib/core/widgets/otp_fields/resend_code_timer.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Countdown text ("Resend code in 00:30") | `Text` | read | `common_resendTimer_countdownText` | `CommonWidgetKeys.resendCountdown` |
| "Resend code" link after the countdown | `AppTextLink` | tap | `common_resendTimer_resendButton` | `CommonWidgetKeys.resendCodeButton` |

### Password field

`lib/core/widgets/text_fields/password_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Show / hide password toggle | `PressableContainer` | tap | `common_passwordField_visibilityToggle` | `CommonWidgetKeys.passwordVisibilityToggle` |

### OTP field

`lib/core/widgets/otp_fields/otp_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Whole OTP input (type the full code) | `TextField` | type | `common_otpField_input` | `CommonWidgetKeys.otpInput` |

### Flavor banner (DEV / STAGING, every screen)

`lib/app/flavor_banner.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Flavor ribbon, top-right | `Banner` | read | `common_shared_flavorBanner` | `CommonWidgetKeys.flavorBanner` |

### Loading overlay

`lib/core/widgets/dialogs/app_loading_overlay.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Blocking loading overlay | `AppLoadingOverlay` | wait | `common_loadingOverlay_page` | `CommonWidgetKeys.loadingOverlay` |

### Calendar

`lib/core/widgets/calendar/app_calendar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| "July 2025" month title | `Text` | read | `common_calendar_monthText` | `CommonWidgetKeys.calendarMonthText` |
| ‹ previous month | `PressableContainer` | tap | `common_calendar_previousMonthButton` | `CommonWidgetKeys.calendarPreviousMonthButton` |
| › next month | `PressableContainer` | tap | `common_calendar_nextMonthButton` | `CommonWidgetKeys.calendarNextMonthButton` |
| Day of the shown month by date (yyyy-MM-dd) | `PressableContainer` | tap | `common_calendar_day_<yyyy-MM-dd>` | `CommonWidgetKeys.calendarDay(String id)` |

### Phone field

`lib/core/widgets/text_fields/phone_field.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | `PressableContainer` | tap | `common_phoneField_countryCodeButton` | `CommonWidgetKeys.phoneFieldCountryCodeButton` |

### Country picker

`lib/core/widgets/bottom_sheets/country_picker_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Country picker sheet root | `Column` | wait | `common_countryPicker_page` | `CommonWidgetKeys.countryPickerSheet` |
| Search by name or dial code | `CustomFormField` | type | `common_countryPicker_searchField` | `CommonWidgetKeys.countryPickerSearchField` |
| Country row by ISO code (e.g. US) | `PressableContainer` | tap | `common_countryPicker_item_<isoCode>` | `CommonWidgetKeys.countryPickerItem(String isoCode)` |

### Image source picker

`lib/core/widgets/dialogs/image_source_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Image source dialog root | `AppDialog` | wait | `common_imageSource_page` | `CommonWidgetKeys.imageSourceDialog` |
| "Take Photo" option | `AppButton` | tap | `common_imageSource_cameraTile` | `CommonWidgetKeys.imageSourceCameraButton` |
| "Choose from Gallery" option | `AppButton` | tap | `common_imageSource_galleryTile` | `CommonWidgetKeys.imageSourceGalleryButton` |

### Update available

`lib/core/widgets/dialogs/update_available_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Update available dialog root | `AppDialog` | wait | `common_updateAvailable_page` | `CommonWidgetKeys.updateAvailableDialog` |
| "Update Now" button | `AppButton` | tap | `common_updateAvailable_updateNowButton` | `CommonWidgetKeys.updateAvailableUpdateNowButton` |
| "Update Later" link | `PressableContainer` | tap | `common_updateAvailable_updateLaterButton` | `CommonWidgetKeys.updateAvailableUpdateLaterButton` |

### Rating bar

`lib/core/widgets/rating/app_rating_bar.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Star by its number (1–5) | `PressableContainer` | tap | `common_ratingBar_starButton_<star>` | `CommonWidgetKeys.ratingStar(int star)` |

### Page not found

`lib/core/widgets/page_not_found_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page not found root (unknown route) | `AppScaffold` | wait | `common_pageNotFound_page` | `CommonWidgetKeys.pageNotFoundPage` |
| "Go Back" / "Back to Home" | `AppButton` | tap | `common_pageNotFound_backButton` | `CommonWidgetKeys.pageNotFoundBackButton` |

### Web page

`lib/core/widgets/web_view/app_web_view_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Web page root | `AppScaffold` | wait | `common_webPage_page` | `CommonWidgetKeys.webPagePage` |
| The page content | `WebViewWidget` | read | `common_webPage_webView` | `CommonWidgetKeys.webPageView` |
| Load error | `AppEmptyState` | read | `common_webPage_errorState` | `CommonWidgetKeys.webPageErrorState` |
| Retry after a load error | `AppButton` | tap | `common_webPage_retryButton` | `CommonWidgetKeys.webPageRetryButton` |

### Image viewer

`lib/core/widgets/image_viewer/image_viewer_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Image viewer root | `Scaffold` | wait | `common_imageViewer_page` | `CommonWidgetKeys.imageViewerPage` |
| The zoomable image | `InteractiveViewer` | pinch | `common_imageViewer_image` | `CommonWidgetKeys.imageViewerImage` |

## Auth

### Welcome

`lib/features/auth/presentation/screens/welcome_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_welcome_page` | `AuthWidgetKeys.welcomePage` |
| Tagline under the logo | `Text` | read | `auth_welcome_taglineText` | `AuthWidgetKeys.welcomeTaglineText` |
| "Continue with email" | `AppButton` | tap | `auth_welcome_emailButton` | `AuthWidgetKeys.welcomeEmailButton` |
| "Continue with Apple" | `AppButton` | tap | `auth_welcome_appleButton` | `AuthWidgetKeys.welcomeAppleButton` |
| "Continue with Google" | `AppButton` | tap | `auth_welcome_googleButton` | `AuthWidgetKeys.welcomeGoogleButton` |
| "Sign Up" link | `AppTextLink` | tap | `auth_welcome_signUpLink` | `AuthWidgetKeys.welcomeSignUpLink` |

### Login

`lib/features/auth/presentation/screens/login_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_login_page` | `AuthWidgetKeys.loginPage` |
| Email | `EmailField` | type | `auth_login_emailField` | `AuthWidgetKeys.loginEmailField` |
| Password | `PasswordField` | type | `auth_login_passwordField` | `AuthWidgetKeys.loginPasswordField` |
| "Forgot password?" | `AppTextLink` | tap | `auth_login_forgotPasswordLink` | `AuthWidgetKeys.loginForgotPasswordLink` |
| "Login" | `AppButton` | tap | `auth_login_loginButton` | `AuthWidgetKeys.loginButton` |
| "Sign Up" link | `AppTextLink` | tap | `auth_login_signUpLink` | `AuthWidgetKeys.loginSignUpLink` |
| "Terms and Conditions" | `AppTextLink` | tap | `auth_legal_termsLink` | `AuthWidgetKeys.termsLink` |
| "Privacy Policy" | `AppTextLink` | tap | `auth_legal_privacyLink` | `AuthWidgetKeys.privacyLink` |

### Sign up

`lib/features/auth/presentation/screens/sign_up_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_signUp_page` | `AuthWidgetKeys.signUpPage` |
| Profile photo (edit badge: CommonWidgetKeys.avatarEditButton) | `AppAvatar` | read | `auth_signUp_photoImage` | `AuthWidgetKeys.signUpPhotoImage` |
| Missing photo error | `Text` | read | `auth_signUp_photoErrorText` | `AuthWidgetKeys.signUpPhotoErrorText` |
| Full name | `CustomFormField` | type | `auth_signUp_fullNameField` | `AuthWidgetKeys.signUpFullNameField` |
| Email | `EmailField` | type | `auth_signUp_emailField` | `AuthWidgetKeys.signUpEmailField` |
| Phone number | `PhoneField` | type | `auth_signUp_phoneField` | `AuthWidgetKeys.signUpPhoneField` |
| Password | `PasswordField` | type | `auth_signUp_passwordField` | `AuthWidgetKeys.signUpPasswordField` |
| Accept terms | `AppCheckbox` | tap | `auth_signUp_termsCheckbox` | `AuthWidgetKeys.signUpTermsCheckbox` |
| "Terms and Conditions" link in the checkbox label | `Text` | tap | `auth_signUp_termsLink` | `AuthWidgetKeys.signUpTermsLink` |
| "Privacy Policy" link in the checkbox label | `Text` | tap | `auth_signUp_privacyLink` | `AuthWidgetKeys.signUpPrivacyLink` |
| Terms not accepted error | `Text` | read | `auth_signUp_termsErrorText` | `AuthWidgetKeys.signUpTermsErrorText` |
| "Create Account" | `AppButton` | tap | `auth_signUp_createAccountButton` | `AuthWidgetKeys.signUpCreateAccountButton` |
| "Log in" link | `AppTextLink` | tap | `auth_signUp_loginLink` | `AuthWidgetKeys.signUpLoginLink` |

### Verify code (sign-up + reset)

`lib/features/auth/presentation/screens/verify_otp_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_verifyOtp_page` | `AuthWidgetKeys.verifyOtpPage` |
| "Verify" | `AppButton` | tap | `auth_verifyOtp_verifyButton` | `AuthWidgetKeys.verifyOtpVerifyButton` |
| "Change email" / "Change phone number" | `AppTextLink` | tap | `auth_verifyOtp_changeLink` | `AuthWidgetKeys.verifyOtpChangeLink` |

### Forgot password

`lib/features/auth/presentation/screens/forgot_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_forgotPassword_page` | `AuthWidgetKeys.forgotPasswordPage` |
| Phone number | `PhoneField` | type | `auth_forgotPassword_phoneField` | `AuthWidgetKeys.forgotPasswordPhoneField` |
| "Send Verification Code" | `AppButton` | tap | `auth_forgotPassword_sendButton` | `AuthWidgetKeys.forgotPasswordSendButton` |

### Reset password

`lib/features/auth/presentation/screens/reset_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_resetPassword_page` | `AuthWidgetKeys.resetPasswordPage` |
| New password | `PasswordField` | type | `auth_resetPassword_passwordField` | `AuthWidgetKeys.resetPasswordField` |
| New password show / hide toggle | `PressableContainer` | tap | `auth_resetPassword_passwordToggle` | `AuthWidgetKeys.resetPasswordToggle` |
| Confirm password | `PasswordField.confirm` | type | `auth_resetPassword_confirmField` | `AuthWidgetKeys.resetPasswordConfirmField` |
| Confirm password show / hide toggle | `PressableContainer` | tap | `auth_resetPassword_confirmToggle` | `AuthWidgetKeys.resetPasswordConfirmToggle` |
| "Reset Password" | `AppButton` | tap | `auth_resetPassword_resetButton` | `AuthWidgetKeys.resetPasswordButton` |

### Vehicle details (sign-up step 3)

`lib/features/auth/presentation/screens/vehicle_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_vehicleDetails_page` | `AuthWidgetKeys.vehicleDetailsPage` |
| Vehicle type | `AppSelectField` | tap | `auth_vehicleDetails_vehicleTypeField` | `AuthWidgetKeys.vehicleDetailsVehicleTypeField` |
| Vehicle type option in the sheet (sedan / suv / businessSuv / firstClass) | `AppOptionSheet row` | tap | `auth_vehicleDetails_vehicleTypeOption_<name>` | `AuthWidgetKeys.vehicleDetailsVehicleTypeOption(VehicleType type)` |
| Vehicle make | `CustomFormField` | type | `auth_vehicleDetails_vehicleMakeField` | `AuthWidgetKeys.vehicleDetailsVehicleMakeField` |
| Vehicle name (model) | `CustomFormField` | type | `auth_vehicleDetails_vehicleNameField` | `AuthWidgetKeys.vehicleDetailsVehicleNameField` |
| Image card per document (vehicleImage / drivingLicense / vehicleRegistrationImage / insuranceImage / tcpCertificate / idCardInsurance / vehicleInspection / airportImage) | `AppImageUploadTile` | tap | `auth_vehicleDetails_documentTile_<name>` | `AuthWidgetKeys.vehicleDetailsDocumentTile(DriverDocument document)` |
| Remove button on a filled image card, shown after tapping it (same documents as the card) | `PressableContainer` | tap | `auth_vehicleDetails_documentDeleteButton_<name>` | `AuthWidgetKeys.vehicleDetailsDocumentDeleteButton( DriverDocument document, )` |
| Expiry date per document (drivingLicense / vehicleRegistrationImage / insuranceImage) | `AppSelectField` | tap | `auth_vehicleDetails_expiryField_<name>` | `AuthWidgetKeys.vehicleDetailsExpiryField(DriverDocument document)` |
| "I have an airport permit" | `AppCheckbox` | tap | `auth_vehicleDetails_airportPermitCheckbox` | `AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox` |
| VIN number | `CustomFormField` | type | `auth_vehicleDetails_registrationNumberField` | `AuthWidgetKeys.vehicleDetailsRegistrationNumberField` |
| Plate number | `CustomFormField` | type | `auth_vehicleDetails_plateNumberField` | `AuthWidgetKeys.vehicleDetailsPlateNumberField` |
| "Continue" | `AppButton` | tap | `auth_vehicleDetails_continueButton` | `AuthWidgetKeys.vehicleDetailsContinueButton` |
| "Save Changes" (Settings → Vehicle Details) | `AppButton` | tap | `auth_vehicleDetails_saveButton` | `AuthWidgetKeys.vehicleDetailsSaveButton` |

### Sign-up completed

`lib/features/auth/presentation/screens/sign_up_completed_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `auth_signUpCompleted_page` | `AuthWidgetKeys.signUpCompletedPage` |
| "Sign up completed successfully" | `Text` | read | `auth_signUpCompleted_titleText` | `AuthWidgetKeys.signUpCompletedTitleText` |
| Pending-review message | `Text` | read | `auth_signUpCompleted_messageText` | `AuthWidgetKeys.signUpCompletedMessageText` |
| "Back to login" | `AppButton` | tap | `auth_signUpCompleted_goHomeButton` | `AuthWidgetKeys.signUpCompletedGoHomeButton` |

## Chat

### Chat

`lib/features/chat/presentation/screens/chat_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `chat_chat_page` | `ChatWidgetKeys.page` |
| App bar: other person's name and subtitle | `AppAppBar` | read | `chat_chat_appBar` | `ChatWidgetKeys.appBar` |
| Message list | `ListView` | scroll | `chat_chat_messageList` | `ChatWidgetKeys.messageList` |
| No conversations yet | `AppEmptyState` | read | `chat_chat_emptyState` | `ChatWidgetKeys.emptyState` |
| Message bubble by message id | `ChatBubble` | read | `chat_chat_messageBubble_<id>` | `ChatWidgetKeys.messageBubble(String id)` |
| Retry a failed message by message id | `PressableContainer` | tap | `chat_chat_retryLink_<id>` | `ChatWidgetKeys.retryLink(String id)` |
| Message input | `CustomFormField` | type | `chat_chat_messageField` | `ChatWidgetKeys.messageField` |
| Send a photo (camera or gallery) | `PressableContainer` | tap | `chat_chat_attachButton` | `ChatWidgetKeys.attachButton` |
| Send message | `PressableContainer` | tap | `chat_chat_sendButton` | `ChatWidgetKeys.sendButton` |
| Photo in an image message by message id; opens the viewer | `UniversalImage` | tap | `chat_chat_imageMessage_<id>` | `ChatWidgetKeys.imageMessage(String id)` |

### Messages

`lib/features/chat/presentation/screens/conversations_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `chat_conversations_page` | `ChatWidgetKeys.conversationsPage` |
| Search by name | `CustomFormField` | type | `chat_conversations_searchField` | `ChatWidgetKeys.conversationsSearchField` |
| Conversation list | `CustomScrollView` | scroll | `chat_conversations_list` | `ChatWidgetKeys.conversationsList` |
| No conversations | `AppEmptyState` | read | `chat_conversations_emptyState` | `ChatWidgetKeys.conversationsEmptyState` |
| Conversation row by conversation id | `ConversationTile` | tap, long-press | `chat_conversations_tile_<id>` | `ChatWidgetKeys.conversationTile(String id)` |
| Other person's name by conversation id | `Text` | read | `chat_conversations_nameText_<id>` | `ChatWidgetKeys.conversationNameText(String id)` |
| Unread count by conversation id | `ChatUnreadBadge` | read | `chat_conversations_unreadBadge_<id>` | `ChatWidgetKeys.conversationUnreadBadge(String id)` |
| Delete chat confirmation | `AppDialog` | wait | `chat_conversations_deleteDialog` | `ChatWidgetKeys.deleteDialog` |
| Confirm delete | `AppButton` | tap | `chat_conversations_deleteConfirmButton` | `ChatWidgetKeys.deleteConfirmButton` |

## Dashboard

### Dashboard shell

`lib/features/dashboard/presentation/screens/dashboard_shell.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `dashboard_shell_page` | `DashboardWidgetKeys.page` |

### On-trip card

`lib/features/dashboard/presentation/widgets/on_trip_cards.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Floating ride card by booking id, opens Active Ride | `PressableContainer` | tap | `dashboard_onTrip_rideCard_<id>` | `DashboardWidgetKeys.onTripCard(String id)` |
| Booking type by booking id ("Pickup / Drop Off", "Hourly · 3 hours") | `AppToneBadge` | read | `dashboard_onTrip_bookingType_<id>` | `DashboardWidgetKeys.onTripBookingType(String id)` |
| Addresses by booking id (pickup only on hourly rides) | `RouteStops` | read | `dashboard_onTrip_route_<id>` | `DashboardWidgetKeys.onTripRoute(String id)` |
| Swipeable cards when several rides are under way | `PageView` | scroll | `dashboard_onTrip_carousel` | `DashboardWidgetKeys.onTripCarousel` |

## Earnings

### Earnings

`lib/features/earnings/presentation/screens/earnings_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `earnings_earnings_page` | `EarningsWidgetKeys.page` |
| Filter action (opens the filter sheet) | `AppTextLink` | tap | `earnings_earnings_filterButton` | `EarningsWidgetKeys.filterButton` |
| Scrollable content | `CustomScrollView` | scroll | `earnings_earnings_scrollView` | `EarningsWidgetKeys.scrollView` |
| Total earnings amount | `Text` | read | `earnings_earnings_totalEarningsText` | `EarningsWidgetKeys.totalEarningsText` |
| Total earnings loading dots | `LoadingDots` | read | `earnings_earnings_totalEarningsLoading` | `EarningsWidgetKeys.totalEarningsLoading` |
| "Latest Transactions" title (latest week with rides only) | `Text` | read | `earnings_earnings_latestTransactionsTitle` | `EarningsWidgetKeys.latestTransactionsTitle` |
| Selected week (opens the filter sheet) | `EarningsWeekSummary` | tap | `earnings_earnings_weekSummary` | `EarningsWidgetKeys.weekSummary` |
| Selected week's dates | `Text` | read | `earnings_earnings_selectedWeekText` | `EarningsWidgetKeys.selectedWeekText` |
| Selected week's payout status (Paid / Pending) | `AppStatusLabel` | read | `earnings_earnings_weekStatusBadge` | `EarningsWidgetKeys.weekStatusBadge` |
| No transactions yet | `AppEmptyState` | read | `earnings_earnings_emptyState` | `EarningsWidgetKeys.emptyState` |
| Transaction card by booking id | `EarningsTransactionCard` | read | `earnings_earnings_transactionCard_<id>` | `EarningsWidgetKeys.transactionCard(String id)` |
| Transaction amount by booking id | `Text` | read | `earnings_earnings_transactionAmountText_<id>` | `EarningsWidgetKeys.transactionAmountText(String id)` |

### Filter sheet

`lib/features/earnings/presentation/widgets/earnings_filter_sheet.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Sheet root | `EarningsFilterSheet` | wait | `earnings_filterSheet_sheet` | `EarningsWidgetKeys.filterSheet` |
| "Latest week" (only on an older week) | `AppTextLink` | tap | `earnings_filterSheet_clearFiltersButton` | `EarningsWidgetKeys.clearFiltersButton` |
| Week chips row (scrolls horizontally) | `SingleChildScrollView` | scroll | `earnings_filterSheet_weekList` | `EarningsWidgetKeys.weekList` |
| Week chip by weekString | `AppChip` | tap | `earnings_filterSheet_weekChip_<week>` | `EarningsWidgetKeys.weekChip(String week)` |
| "Show earnings" | `AppButton` | tap | `earnings_filterSheet_applyFiltersButton` | `EarningsWidgetKeys.applyFiltersButton` |
| "No weeks yet" | `Text` | read | `earnings_filterSheet_noWeeksText` | `EarningsWidgetKeys.noWeeksText` |

## History

### History

`lib/features/history/presentation/screens/history_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `history_history_page` | `HistoryWidgetKeys.page` |
| Upcoming / Completed / Cancelled tabs | `AppSegmentedControl` | tap | `history_history_tabsSegmented` | `HistoryWidgetKeys.tabsSegmented` |
| Ride list by tab (completed, cancelled) | `CustomScrollView` | scroll | `history_history_scrollView_<tab>` | `HistoryWidgetKeys.scrollView(String tab)` |
| No rides on a tab, by tab (completed, cancelled) | `AppEmptyState` | read | `history_history_emptyState_<tab>` | `HistoryWidgetKeys.emptyState(String tab)` |
| Ride card by booking id | `RideSummaryCard` | read | `history_history_rideCard_<id>` | `HistoryWidgetKeys.rideCard(String id)` |
| Ride status by booking id | `AppStatusLabel` | read | `history_history_statusLabel_<id>` | `HistoryWidgetKeys.statusLabel(String id)` |
| Ride's fare total by booking id | `Text` | read | `history_history_amountText_<id>` | `HistoryWidgetKeys.amountText(String id)` |

## Rides

### Upcoming Rides

`lib/features/rides/presentation/widgets/upcoming_rides_list.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Scrollable content | `CustomScrollView` | scroll | `rides_upcomingRides_scrollView` | `RidesWidgetKeys.scrollView` |
| No upcoming rides | `AppEmptyState` | read | `rides_upcomingRides_emptyState` | `RidesWidgetKeys.emptyState` |
| Ride card by booking id | `RideSummaryCard` | tap, read | `rides_upcomingRides_rideCard_<id>` | `RidesWidgetKeys.rideCard(String id)` |
| View ride details link by booking id | `AppTextLink` | tap | `rides_upcomingRides_viewDetailsLink_<id>` | `RidesWidgetKeys.viewDetailsLink(String id)` |
| Ride status by booking id | `AppStatusLabel` | read | `rides_upcomingRides_statusLabel_<id>` | `RidesWidgetKeys.statusLabel(String id)` |
| "Overdue" chip by booking id | `AppToneBadge` | read | `rides_upcomingRides_overdueBadge_<id>` | `RidesWidgetKeys.overdueBadge(String id)` |
| New request badge by booking id | `AppToneBadge` | read | `rides_upcomingRides_requestBadge_<id>` | `RidesWidgetKeys.requestBadge(String id)` |
| Time left to answer by booking id | `Text` | read | `rides_upcomingRides_countdownText_<id>` | `RidesWidgetKeys.requestCardCountdownText(String id)` |
| Accept request by booking id | `AppButton` | tap | `rides_upcomingRides_acceptButton_<id>` | `RidesWidgetKeys.acceptButton(String id)` |
| Reject request by booking id | `AppTextLink` | tap | `rides_upcomingRides_rejectButton_<id>` | `RidesWidgetKeys.rejectButton(String id)` |

### Ongoing Rides

`lib/features/rides/presentation/screens/ongoing_rides_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rides_ongoingRides_page` | `RidesWidgetKeys.ongoingPage` |
| Scrollable content | `CustomScrollView` | scroll | `rides_ongoingRides_scrollView` | `RidesWidgetKeys.ongoingScrollView` |
| No ongoing rides | `AppEmptyState` | read | `rides_ongoingRides_emptyState` | `RidesWidgetKeys.ongoingEmptyState` |
| Ride card by booking id, opens Active Ride | `RideSummaryCard` | tap, read | `rides_ongoingRides_rideCard_<id>` | `RidesWidgetKeys.ongoingRideCard(String id)` |

### Ride Details

`lib/features/rides/presentation/screens/ride_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rides_rideDetails_page` | `RidesWidgetKeys.detailsPage` |
| Route map | `RideRouteMap` | read | `rides_rideDetails_map` | `RidesWidgetKeys.detailsMap` |
| Pickup date and time | `Text` | read | `rides_rideDetails_dateTimeText` | `RidesWidgetKeys.detailsDateTimeText` |
| Ride status | `AppStatusLabel` | read | `rides_rideDetails_statusLabel` | `RidesWidgetKeys.detailsStatusLabel` |
| "Overdue" chip | `AppToneBadge` | read | `rides_rideDetails_overdueBadge` | `RidesWidgetKeys.detailsOverdueBadge` |
| Cancelled by | `AppDetailRow` | read | `rides_rideDetails_cancelledByRow` | `RidesWidgetKeys.detailsCancelledByRow` |
| Cancelled on / Rejected on | `AppDetailRow` | read | `rides_rideDetails_cancelledAtRow` | `RidesWidgetKeys.detailsCancelledAtRow` |
| Cancellation reason | `AppDetailRow` | read | `rides_rideDetails_cancellationReasonRow` | `RidesWidgetKeys.detailsCancellationReasonRow` |
| Rider | `RideRiderHeader` | read | `rides_rideDetails_riderTile` | `RidesWidgetKeys.detailsRiderTile` |
| Chat with rider | `AppCircleButton` | tap | `rides_rideDetails_chatButton` | `RidesWidgetKeys.detailsChatButton` |
| Unread messages from the rider on the chat button | `ChatUnreadBadge` | read | `rides_rideDetails_chatUnreadBadge` | `RidesWidgetKeys.detailsChatUnreadBadge` |
| Call rider | `AppCircleButton` | tap | `rides_rideDetails_callButton` | `RidesWidgetKeys.detailsCallButton` |
| Vehicle | `Row` | read | `rides_rideDetails_vehicleRow` | `RidesWidgetKeys.detailsVehicleRow` |
| Trip card (time, stops, note) | `RideTripCard` | read | `rides_rideDetails_routeBox` | `RidesWidgetKeys.detailsRouteBox` |
| Booking ID | `Text.rich` | read | `rides_rideDetails_bookingIdRow` | `RidesWidgetKeys.detailsBookingIdRow` |
| "Booked On: …" below the booking ID | `Text.rich` | read | `rides_rideDetails_bookedOnRow` | `RidesWidgetKeys.detailsBookedOnRow` |
| Airport details | `AppSectionCard` | read | `rides_rideDetails_airportCard` | `RidesWidgetKeys.detailsAirportCard` |
| Terminal number | `Text (trip card)` | read | `rides_rideDetails_terminalRow` | `RidesWidgetKeys.detailsTerminalRow` |
| Flight number | `Text (trip card)` | read | `rides_rideDetails_flightNumberRow` | `RidesWidgetKeys.detailsFlightNumberRow` |
| Meet & greet | `AppCheckbox` | read | `rides_rideDetails_meetAndGreetRow` | `RidesWidgetKeys.detailsMeetAndGreetRow` |
| Meet & greet name | `Text (trip card)` | read | `rides_rideDetails_meetAndGreetNameRow` | `RidesWidgetKeys.detailsMeetAndGreetNameRow` |
| Kids booster seat | `AppCheckbox` | read | `rides_rideDetails_boosterSeatRow` | `RidesWidgetKeys.detailsBoosterSeatRow` |
| Notes | `Text` | read | `rides_rideDetails_notesText` | `RidesWidgetKeys.detailsNotesText` |
| Fare subtotal | `AppDetailRow` | read | `rides_rideDetails_fareSubtotalRow` | `RidesWidgetKeys.detailsFareSubtotalRow` |
| Fare total | `AppDetailRow` | read | `rides_rideDetails_fareTotalRow` | `RidesWidgetKeys.detailsFareTotalRow` |
| Cancel Ride | `AppTextLink` | tap | `rides_rideDetails_cancelRideButton` | `RidesWidgetKeys.detailsCancelRideButton` |
| Fare line by fare key | `AppDetailRow` | read | `rides_rideDetails_fareRow_<key>` | `RidesWidgetKeys.detailsFareRow(String key)` |
| Go to Ride (opens Active Ride) | `AppButton` | tap | `rides_rideDetails_goToRideButton` | `RidesWidgetKeys.detailsGoToRideButton` |
| "You can start at 1:30 PM" under a disabled Go to Ride | `Text` | read | `rides_rideDetails_startAtText` | `RidesWidgetKeys.detailsStartAtText` |

### Cancel ride dialog

`lib/features/rides/presentation/widgets/cancel_ride_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root | `AppDialog` | wait | `rides_cancelRide_dialog` | `RidesWidgetKeys.cancelDialog` |
| Yes, Cancel | `AppButton` | tap | `rides_cancelRide_confirmButton` | `RidesWidgetKeys.cancelConfirmButton` |

### Reject ride dialog

`lib/features/rides/presentation/widgets/cancel_ride_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root | `AppDialog` | wait | `rides_rejectRide_dialog` | `RidesWidgetKeys.rejectDialog` |
| Yes, Reject | `AppButton` | tap | `rides_rejectRide_confirmButton` | `RidesWidgetKeys.rejectConfirmButton` |

### Ride Request (Ride Details, open offer)

`lib/features/rides/presentation/screens/ride_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rides_rideRequest_page` | `RidesWidgetKeys.requestPage` |
| Route map | `RideRouteMap` | read | `rides_rideRequest_map` | `RidesWidgetKeys.requestMap` |
| Pickup date & time | `Text` | read | `rides_rideRequest_dateTimeText` | `RidesWidgetKeys.requestDateTimeText` |
| Driver's earning | `AppDetailRow` | read | `rides_rideRequest_earningRow` | `RidesWidgetKeys.requestEarningRow` |
| Rider | `RideRiderHeader` | read | `rides_rideRequest_riderTile` | `RidesWidgetKeys.requestRiderTile` |
| Vehicle and fare | `RideVehicleRow` | read | `rides_rideRequest_vehicleRow` | `RidesWidgetKeys.requestVehicleRow` |
| Trip card (time, stops, note) | `RideTripCard` | read | `rides_rideRequest_routeBox` | `RidesWidgetKeys.requestRouteBox` |
| Rider's note | `Text` | read | `rides_rideRequest_noteText` | `RidesWidgetKeys.requestNoteText` |
| Kids booster seat | `AppCheckbox` | read | `rides_rideRequest_boosterSeatCheckbox` | `RidesWidgetKeys.requestBoosterSeatCheckbox` |
| Time left to answer | `Text` | read | `rides_rideRequest_countdownText` | `RidesWidgetKeys.requestCountdownText` |
| Accept | `AppButton` | tap | `rides_rideRequest_acceptButton` | `RidesWidgetKeys.requestAcceptButton` |
| Reject | `AppTextLink` | tap | `rides_rideRequest_rejectLink` | `RidesWidgetKeys.requestRejectLink` |

### Active Ride

`lib/features/rides/presentation/screens/active_ride_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rides_activeRide_page` | `RidesWidgetKeys.activePage` |
| Map with route and driver position | `AppMap` | read | `rides_activeRide_map` | `RidesWidgetKeys.activeMap` |
| Ride type title | `Text` | read | `rides_activeRide_titleText` | `RidesWidgetKeys.activeTitleText` |
| Rider photo, name and rating | `RideRiderHeader` | read | `rides_activeRide_riderHeader` | `RidesWidgetKeys.activeRiderHeader` |
| Chat with rider | `AppCircleButton` | tap | `rides_activeRide_chatButton` | `RidesWidgetKeys.activeChatButton` |
| Unread messages from the rider on the chat button | `ChatUnreadBadge` | read | `rides_activeRide_chatUnreadBadge` | `RidesWidgetKeys.activeChatUnreadBadge` |
| Call rider | `AppCircleButton` | tap | `rides_activeRide_callButton` | `RidesWidgetKeys.activeCallButton` |
| Booking ID | `Text` | read | `rides_activeRide_bookingIdText` | `RidesWidgetKeys.activeBookingIdText` |
| Booked on | `Text` | read | `rides_activeRide_bookedOnText` | `RidesWidgetKeys.activeBookedOnText` |
| Pickup time | `AppDetailRow` | read | `rides_activeRide_pickupTimeRow` | `RidesWidgetKeys.activePickupTimeRow` |
| Pickup and drop-off | `RouteCard` | read | `rides_activeRide_routeBox` | `RidesWidgetKeys.activeRouteBox` |
| Open directions in Google Maps | `AppCircleButton` | tap | `rides_activeRide_openInMapsButton` | `RidesWidgetKeys.activeOpenInMapsButton` |
| Next step (Enroute / Arrived / Start Ride / Complete Ride) | `AppButton` | tap, read | `rides_activeRide_stepButton` | `RidesWidgetKeys.activeStepButton` |
| "You can start at 1:30 PM" under a disabled Enroute | `Text` | read | `rides_activeRide_startAtText` | `RidesWidgetKeys.activeStartAtText` |
| Cancel ride | `AppTextLink` | tap | `rides_activeRide_cancelLink` | `RidesWidgetKeys.activeCancelLink` |

### Ride offer dialog

`lib/features/rides/presentation/widgets/ride_offer_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root | `RideOfferDialog` | wait | `rides_rideOffer_dialog` | `RidesWidgetKeys.offerDialog` |
| Close | `AppCircleButton` | tap | `rides_rideOffer_closeButton` | `RidesWidgetKeys.offerCloseButton` |
| Pickup date and time | `Text` | read | `rides_rideOffer_dateTimeText` | `RidesWidgetKeys.offerDateTimeText` |
| Pickup and drop-off | `RouteCard` | read | `rides_rideOffer_routeBox` | `RidesWidgetKeys.offerRouteBox` |
| Your earning | `AppDetailRow` | read | `rides_rideOffer_earningRow` | `RidesWidgetKeys.offerEarningRow` |
| Vehicle, trip and fare | `RideVehicleRow` | read | `rides_rideOffer_vehicleRow` | `RidesWidgetKeys.offerVehicleRow` |
| Time left to answer | `Text` | read | `rides_rideOffer_countdownText` | `RidesWidgetKeys.offerCountdownText` |
| Reject | `DeclineRideLink` | tap | `rides_rideOffer_rejectButton` | `RidesWidgetKeys.offerRejectButton` |
| Accept | `AppButton` | tap | `rides_rideOffer_acceptButton` | `RidesWidgetKeys.offerAcceptButton` |

### Complete trip dialog

`lib/features/rides/presentation/screens/active_ride_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root | `AppDialog` | wait | `rides_completeTrip_dialog` | `RidesWidgetKeys.completeTripDialog` |
| Yes, Complete | `AppButton` | tap | `rides_completeTrip_confirmButton` | `RidesWidgetKeys.completeTripConfirmButton` |

### Rate Rider

`lib/features/rides/presentation/screens/rate_rider_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `rides_rateRider_page` | `RidesWidgetKeys.ratePage` |
| App bar (Rate your rider) | `AppAppBar` | read | `rides_rateRider_appBar` | `RidesWidgetKeys.rateAppBar` |
| Skip | `AppTextLink` | tap | `rides_rateRider_skipLink` | `RidesWidgetKeys.rateSkipLink` |
| Your ride is complete! | `Text` | read | `rides_rateRider_titleText` | `RidesWidgetKeys.rateTitleText` |
| Booked on | `Text` | read | `rides_rateRider_bookedOnText` | `RidesWidgetKeys.rateBookedOnText` |
| Stars | `AppRatingBar` | tap | `rides_rateRider_ratingBar` | `RidesWidgetKeys.rateRatingBar` |
| Rider photo, name and rating | `RideRiderHeader` | read | `rides_rateRider_riderHeader` | `RidesWidgetKeys.rateRiderHeader` |
| Feedback | `CustomFormField` | type | `rides_rateRider_remarksField` | `RidesWidgetKeys.rateRemarksField` |
| Submit | `AppButton` | tap | `rides_rateRider_submitButton` | `RidesWidgetKeys.rateSubmitButton` |

## Settings

### Settings

`lib/features/settings/presentation/screens/settings_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `settings_settings_page` | `SettingsWidgetKeys.page` |
| Scrollable menu | `SingleChildScrollView` | swipe | `settings_settings_scrollView` | `SettingsWidgetKeys.scrollView` |
| Driver photo | `SettingsHeader` | read | `settings_settings_avatarImage` | `SettingsWidgetKeys.avatarImage` |
| Driver's full name | `Text` | read | `settings_settings_nameText` | `SettingsWidgetKeys.nameText` |
| Driver's email | `Text` | read | `settings_settings_emailText` | `SettingsWidgetKeys.emailText` |
| "Driver Details" row | `SettingsMenuTile` | tap | `settings_settings_driverDetailsTile` | `SettingsWidgetKeys.driverDetailsTile` |
| "Vehicle Details" row | `SettingsMenuTile` | tap | `settings_settings_vehicleDetailsTile` | `SettingsWidgetKeys.vehicleDetailsTile` |
| "Messages" row | `SettingsMenuTile` | tap | `settings_settings_messagesTile` | `SettingsWidgetKeys.messagesTile` |
| Unread chats count on "Messages" | `ChatUnreadBadge` | read | `settings_settings_messagesUnreadBadge` | `SettingsWidgetKeys.messagesUnreadBadge` |
| "Change Password" row | `SettingsMenuTile` | tap | `settings_settings_changePasswordTile` | `SettingsWidgetKeys.changePasswordTile` |
| "Disclaimer" row | `SettingsMenuTile` | tap | `settings_settings_disclaimerTile` | `SettingsWidgetKeys.disclaimerTile` |
| "Terms and Conditions" row | `SettingsMenuTile` | tap | `settings_settings_termsTile` | `SettingsWidgetKeys.termsTile` |
| "Privacy Policy" row | `SettingsMenuTile` | tap | `settings_settings_privacyPolicyTile` | `SettingsWidgetKeys.privacyPolicyTile` |
| "Refund Policy" row | `SettingsMenuTile` | tap | `settings_settings_refundPolicyTile` | `SettingsWidgetKeys.refundPolicyTile` |
| "Copyright" row | `SettingsMenuTile` | tap | `settings_settings_copyrightTile` | `SettingsWidgetKeys.copyrightTile` |
| "Help" row | `SettingsMenuTile` | tap | `settings_settings_helpTile` | `SettingsWidgetKeys.helpTile` |
| "Delete Account" row, opens the confirm dialog | `SettingsMenuTile` | tap | `settings_settings_deleteAccountTile` | `SettingsWidgetKeys.deleteAccountTile` |
| "Logout" row, opens the confirm dialog | `SettingsMenuTile` | tap | `settings_settings_logoutButton` | `SettingsWidgetKeys.logoutButton` |

### Driver Details

`lib/features/settings/presentation/screens/driver_details_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root (view mode) | `Scaffold` | wait | `settings_driverDetails_page` | `SettingsWidgetKeys.driverDetailsPage` |
| "Edit" action (view mode) | `AppTextLink` | tap | `settings_driverDetails_editButton` | `SettingsWidgetKeys.driverDetailsEditButton` |
| Driver photo (both modes) | `AppAvatar` | read | `settings_driverDetails_photoImage` | `SettingsWidgetKeys.driverDetailsPhotoImage` |
| Full name (both modes; editable in edit mode) | `NameField` | type | `settings_driverDetails_nameField` | `SettingsWidgetKeys.driverDetailsNameField` |
| Email (both modes) | `EmailField` | read | `settings_driverDetails_emailField` | `SettingsWidgetKeys.driverDetailsEmailField` |
| Phone number (both modes) | `PhoneField` | read | `settings_driverDetails_phoneField` | `SettingsWidgetKeys.driverDetailsPhoneField` |
| Page root (edit mode) | `Scaffold` | wait | `settings_editDriverDetails_page` | `SettingsWidgetKeys.editDriverDetailsPage` |
| "Save Changes" button (edit mode) | `AppButton` | tap | `settings_editDriverDetails_saveButton` | `SettingsWidgetKeys.editDriverDetailsSaveButton` |
| "Change" link in the email field (edit mode) | `FieldSuffixLink` | tap | `settings_editDriverDetails_emailChangeButton` | `SettingsWidgetKeys.editDriverDetailsEmailChangeButton` |
| "Change" link in the phone field (edit mode) | `FieldSuffixLink` | tap | `settings_editDriverDetails_phoneChangeButton` | `SettingsWidgetKeys.editDriverDetailsPhoneChangeButton` |

### Change Contact Dialog

`lib/features/settings/presentation/widgets/change_contact_dialog.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Dialog root (change email / phone) | `AppDialogFrame` | wait | `settings_changeContact_dialog` | `SettingsWidgetKeys.changeContactDialog` |
| Close (✕) button | `AppCircleButton.close` | tap | `settings_changeContact_closeButton` | `SettingsWidgetKeys.changeContactCloseButton` |
| New email | `EmailField` | type | `settings_changeContact_emailField` | `SettingsWidgetKeys.changeContactEmailField` |
| New phone number | `PhoneField` | type | `settings_changeContact_phoneField` | `SettingsWidgetKeys.changeContactPhoneField` |
| "Send Code" (email / phone) | `AppButton` | tap | `settings_changeContact_sendCodeButton` | `SettingsWidgetKeys.changeContactSendCodeButton` |
| Code sent to the new email / number | `OtpField` | type | `settings_changeContact_otpField` | `SettingsWidgetKeys.changeContactOtpField` |
| "Verify" (saves the new email / number) | `AppButton` | tap | `settings_changeContact_verifyButton` | `SettingsWidgetKeys.changeContactVerifyButton` |
| "Edit email" / "Edit number" (back to the value step) | `AppTextLink` | tap | `settings_changeContact_editNumberLink` | `SettingsWidgetKeys.changeContactEditNumberLink` |

### Change Password

`lib/features/settings/presentation/screens/change_password_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `settings_changePassword_page` | `SettingsWidgetKeys.changePasswordPage` |
| Current password | `PasswordField` | type | `settings_changePassword_currentField` | `SettingsWidgetKeys.changePasswordCurrentField` |
| Current password show / hide toggle | `PressableContainer` | tap | `settings_changePassword_currentToggle` | `SettingsWidgetKeys.changePasswordCurrentToggle` |
| New password | `PasswordField` | type | `settings_changePassword_newField` | `SettingsWidgetKeys.changePasswordNewField` |
| New password show / hide toggle | `PressableContainer` | tap | `settings_changePassword_newToggle` | `SettingsWidgetKeys.changePasswordNewToggle` |
| Confirm new password | `PasswordField` | type | `settings_changePassword_confirmField` | `SettingsWidgetKeys.changePasswordConfirmField` |
| Confirm new password show / hide toggle | `PressableContainer` | tap | `settings_changePassword_confirmToggle` | `SettingsWidgetKeys.changePasswordConfirmToggle` |
| "Save Changes" | `AppButton` | tap | `settings_changePassword_saveButton` | `SettingsWidgetKeys.changePasswordSaveButton` |

## Splash

### Splash

`lib/features/splash/presentation/screens/splash_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `splash_splash_page` | `SplashWidgetKeys.page` |
| Logo, read by screen readers as the app name | `Semantics` | read | `splash_splash_appNameText` | `SplashWidgetKeys.appNameText` |
