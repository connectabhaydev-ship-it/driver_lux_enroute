import 'package:flutter/foundation.dart';

/// Appium / `find.byKey` keys for **shared** widgets used across features
/// (`core/widgets`, app-wide dialogs, toasts). Every value starts with `common_`.
/// Shared widgets set their key here as their constructor default.
///
/// Format (read by `tool/generate_key_mapping.py`): `// ══ Feature:` and
/// `// ── Screen: <name> | <path>` headers, and a `/// Element | Widget | Action`
/// line above each key (`| added YYYY-MM-DD` for keys after the 2026-12-01
/// rollout). Rules: docs/project/rules.md → "Appium widget keys"; guide: docs/project/widget-keys.md.
@immutable
abstract final class CommonWidgetKeys {
  const CommonWidgetKeys._();

  // ══ Feature: Common

  // ── Screen: Avatar | lib/core/widgets/avatar/app_avatar.dart
  /// Edit-photo badge | PressableContainer | tap
  static const avatarEditButton = ValueKey<String>('common_avatar_editButton');

  // ── Screen: Shared buttons | lib/core/widgets/buttons/app_circle_button.dart
  /// Back button (default; a screen with two passes its own) | AppCircleButton.back | tap
  static const backButton = ValueKey<String>('common_shared_backButton');

  /// Close (✕) button of dialogs and sheets | AppCircleButton.close | tap
  static const closeButton = ValueKey<String>('common_shared_closeButton');

  // ── Screen: Map focus button | lib/core/widgets/maps/map_focus_button.dart
  /// Centre the map on my location, or on the whole trip (Ride Details, Active Ride) | MapFocusButton | tap | added 2026-12-03
  static const mapFocusButton = ValueKey<String>('common_map_focusButton');

  /// Fit the map on its route / pins, only on a map that also shows the my location button | MapFocusButton.recenter | tap | added 2026-12-15
  static const mapRecenterButton = ValueKey<String>(
    'common_map_recenterButton',
  );

  // ── Screen: More menu | lib/core/widgets/dropdowns/app_more_menu.dart
  /// ⋮ button (default; a screen passes its own) | AppMoreMenu | tap | added 2026-12-02
  static const moreButton = ValueKey<String>('common_moreMenu_moreButton');

  // ── Screen: Option sheet | lib/core/widgets/bottom_sheets/app_option_sheet.dart
  /// Sheet root (title + options; a screen passes each option's key) | AppOptionSheet | wait | added 2026-12-03
  static const optionSheet = ValueKey<String>('common_optionSheet_page');

  /// Sheet title | Text | read | added 2026-12-03
  static const optionSheetTitle = ValueKey<String>(
    'common_optionSheet_titleText',
  );

  // ── Screen: Draggable sheet | lib/core/widgets/bottom_sheets/app_draggable_sheet.dart
  /// Sheet over a map (large handle; drag to resize) | AppDraggableSheet | swipe | added 2026-12-03
  static const draggableSheet = ValueKey<String>('common_draggableSheet_page');

  // ── Screen: Toast | lib/core/widgets/status/app_toast.dart
  /// Toast card root (swipe to dismiss, hold to pause) | AppToast | wait | added 2026-12-01
  static const toast = ValueKey<String>('common_toast_page');

  /// Title (or the message when there is no title) | Text | read | added 2026-12-01
  static const toastTitle = ValueKey<String>('common_toast_titleText');

  /// Message under the title | Text | read | added 2026-12-01
  static const toastMessage = ValueKey<String>('common_toast_messageText');

  /// Close (✕) | IconButton | tap | added 2026-12-01
  static const toastCloseButton = ValueKey<String>('common_toast_closeButton');

  // ── Screen: Confirmation dialog | lib/core/widgets/dialogs/app_dialog.dart
  /// Dialog card root | AppDialog | wait
  static const dialog = ValueKey<String>('common_dialog_page');

  /// Title | Text | read
  static const dialogTitle = ValueKey<String>('common_dialog_titleText');

  /// Main action ("Yes, Cancel", "Logout") | AppButton | tap
  static const dialogConfirmButton = ValueKey<String>(
    'common_dialog_confirmButton',
  );

  /// Secondary text action ("Cancel") | PressableContainer | tap
  static const dialogCancelButton = ValueKey<String>(
    'common_dialog_cancelButton',
  );

  /// Second button ("Choose from Gallery") | AppButton | tap | added 2026-12-02
  static const dialogSecondaryButton = ValueKey<String>(
    'common_dialog_secondaryButton',
  );

  // ── Screen: Bottom navigation | lib/core/widgets/bottom_nav_bar/app_bottom_nav_bar.dart
  /// Tab by id (the `AppNavItem.id`) | AppBottomNavBar | tap
  static ValueKey<String> bottomNavTab(String id) =>
      ValueKey<String>('common_bottomNav_tab_$id');

  /// LUX logo, opens Ongoing Rides | AppBottomNavBar | tap | added 2026-12-15
  static const bottomNavLogoButton = ValueKey<String>(
    'common_bottomNav_logoButton',
  );

  // removed 2026-12-11: common_bottomNav_tab_rides (Upcoming Rides moved into History)

  // ── Screen: Segmented control | lib/core/widgets/segmented/app_segmented_control.dart
  /// One option ("Upcoming", "Past", "Pickup / Drop Off") by its id | AppSegmentedControl | tap
  static ValueKey<String> segment(String id) =>
      ValueKey<String>('common_segmentedControl_option_$id');

  // removed 2026-12-11: common_segmentedControl_option_ongoing (History's Ongoing tab is now common_segmentedControl_option_upcoming)

  // ── Screen: Resend code timer | lib/core/widgets/otp_fields/resend_code_timer.dart
  /// Countdown text ("Resend code in 00:30") | Text | read
  static const resendCountdown = ValueKey<String>(
    'common_resendTimer_countdownText',
  );

  /// "Resend code" link after the countdown | AppTextLink | tap
  static const resendCodeButton = ValueKey<String>(
    'common_resendTimer_resendButton',
  );

  // ── Screen: Password field | lib/core/widgets/text_fields/password_field.dart
  /// Show / hide password toggle | PressableContainer | tap
  static const passwordVisibilityToggle = ValueKey<String>(
    'common_passwordField_visibilityToggle',
  );

  // ── Screen: OTP field | lib/core/widgets/otp_fields/otp_field.dart
  /// Whole OTP input (type the full code) | TextField | type
  static const otpInput = ValueKey<String>('common_otpField_input');

  // ── Screen: Flavor banner (DEV / STAGING, every screen) | lib/app/flavor_banner.dart
  /// Flavor ribbon, top-right | Banner | read
  static const flavorBanner = ValueKey<String>('common_shared_flavorBanner');

  // ── Screen: Loading overlay | lib/core/widgets/dialogs/app_loading_overlay.dart
  /// Blocking loading overlay | AppLoadingOverlay | wait | added 2026-12-02
  static const loadingOverlay = ValueKey<String>('common_loadingOverlay_page');

  // ── Screen: Calendar | lib/core/widgets/calendar/app_calendar.dart
  /// "July 2025" month title | Text | read | added 2026-12-02
  static const calendarMonthText = ValueKey<String>(
    'common_calendar_monthText',
  );

  /// ‹ previous month | PressableContainer | tap | added 2026-12-02
  static const calendarPreviousMonthButton = ValueKey<String>(
    'common_calendar_previousMonthButton',
  );

  /// › next month | PressableContainer | tap | added 2026-12-02
  static const calendarNextMonthButton = ValueKey<String>(
    'common_calendar_nextMonthButton',
  );

  /// Day of the shown month by date (yyyy-MM-dd) | PressableContainer | tap | added 2026-12-02
  static ValueKey<String> calendarDay(String id) =>
      ValueKey<String>('common_calendar_day_$id');

  // ── Screen: Phone field | lib/core/widgets/text_fields/phone_field.dart
  /// Country code "🇺🇸 +1 ⌄" prefix (opens the picker; locked in production) | PressableContainer | tap | added 2026-12-02
  static const phoneFieldCountryCodeButton = ValueKey<String>(
    'common_phoneField_countryCodeButton',
  );

  // ── Screen: Country picker | lib/core/widgets/bottom_sheets/country_picker_sheet.dart
  /// Country picker sheet root | Column | wait | added 2026-12-02
  static const countryPickerSheet = ValueKey<String>(
    'common_countryPicker_page',
  );

  /// Search by name or dial code | CustomFormField | type | added 2026-12-02
  static const countryPickerSearchField = ValueKey<String>(
    'common_countryPicker_searchField',
  );

  /// Country row by ISO code (e.g. US) | PressableContainer | tap | added 2026-12-02
  static ValueKey<String> countryPickerItem(String isoCode) =>
      ValueKey<String>('common_countryPicker_item_$isoCode');

  // ── Screen: Image source picker | lib/core/widgets/dialogs/image_source_dialog.dart
  /// Image source dialog root | AppDialog | wait | added 2026-12-02
  static const imageSourceDialog = ValueKey<String>('common_imageSource_page');

  /// "Take Photo" option | AppButton | tap | added 2026-12-02
  static const imageSourceCameraButton = ValueKey<String>(
    'common_imageSource_cameraTile',
  );

  /// "Choose from Gallery" option | AppButton | tap | added 2026-12-02
  static const imageSourceGalleryButton = ValueKey<String>(
    'common_imageSource_galleryTile',
  );

  // ── Screen: Update available | lib/core/widgets/dialogs/update_available_dialog.dart
  /// Update available dialog root | AppDialog | wait | added 2026-12-03
  static const updateAvailableDialog = ValueKey<String>(
    'common_updateAvailable_page',
  );

  /// "Update Now" button | AppButton | tap | added 2026-12-03
  static const updateAvailableUpdateNowButton = ValueKey<String>(
    'common_updateAvailable_updateNowButton',
  );

  /// "Update Later" link | PressableContainer | tap | added 2026-12-03
  static const updateAvailableUpdateLaterButton = ValueKey<String>(
    'common_updateAvailable_updateLaterButton',
  );

  // ── Screen: Rating bar | lib/core/widgets/rating/app_rating_bar.dart
  /// Star by its number (1–5) | PressableContainer | tap | added 2026-12-09
  static ValueKey<String> ratingStar(int star) =>
      ValueKey<String>('common_ratingBar_starButton_$star');

  // ── Screen: Page not found | lib/core/widgets/page_not_found_screen.dart
  /// Page not found root (unknown route) | AppScaffold | wait | added 2026-12-11
  static const pageNotFoundPage = ValueKey<String>('common_pageNotFound_page');

  /// "Go Back" / "Back to Home" | AppButton | tap | added 2026-12-11
  static const pageNotFoundBackButton = ValueKey<String>(
    'common_pageNotFound_backButton',
  );

  // ── Screen: Web page | lib/core/widgets/web_view/app_web_view_screen.dart
  /// Web page root | AppScaffold | wait | added 2026-12-11
  static const webPagePage = ValueKey<String>('common_webPage_page');

  /// The page content | WebViewWidget | read | added 2026-12-11
  static const webPageView = ValueKey<String>('common_webPage_webView');

  /// Load error | AppEmptyState | read | added 2026-12-11
  static const webPageErrorState = ValueKey<String>(
    'common_webPage_errorState',
  );

  /// Retry after a load error | AppButton | tap | added 2026-12-11
  static const webPageRetryButton = ValueKey<String>(
    'common_webPage_retryButton',
  );

  // ── Screen: Image viewer | lib/core/widgets/image_viewer/image_viewer_screen.dart
  /// Image viewer root | Scaffold | wait | added 2026-12-11
  static const imageViewerPage = ValueKey<String>('common_imageViewer_page');

  /// The zoomable image | InteractiveViewer | pinch | added 2026-12-11
  static const imageViewerImage = ValueKey<String>('common_imageViewer_image');
}
