# Appium Key Mapping

Generated 2026-12-04 from the widget-keys classes in `lib/core/widget_keys/` by `tool/generate_key_mapping.py`. **Do not edit by hand**: change the keys file and re-run the script. Spreadsheet version: `docs/appium_keys_mapping.xlsx`.

**41 keys** · 4 of them are key builders that end with an id (shown as `<id>`).

## How to use

- Naming: `<feature>_<screen>_<element>` in lowerCamelCase parts, e.g. `auth_signIn_phoneField`.
- Find by key with the Appium Flutter integration driver: `{ using: 'key', value: 'auth_signIn_phoneField' }` (e.g. `driver.execute('flutter: waitForVisible', { locator: { using: 'key', value: '…' }, timeout: 10000 })`), or `find.byValueKey('…')` in Flutter tests.
- Dynamic keys end with an id from the data: a booking id, a vehicle id, a server field key, a date (`yyyy-MM-dd`) or a position (`0`, `1`, …).
- Shared keys (`common_*`) appear on many screens. When one may be on screen more than once (media ⋮ button, document “change” link, item rows), find it as a descendant of the keyed card or page.

## New keys

Keys added, renamed or removed after the first rollout (2026-12-01), newest first. New keys also appear in their normal screen table below.

| Date | Change | Key | Feature | Screen | Widget (element) | Type | Action | Dart | File |
|---|---|---|---|---|---|---|---|---|---|
| 2026-12-03 | added | `common_map_focusButton` | Common | Map focus button | Centre the map on my location (default) | `MapFocusButton` | tap | `CommonWidgetKeys.mapFocusButton` | `lib/core/widgets/maps/map_focus_button.dart` |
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
| Centre the map on my location (default) | `MapFocusButton` | tap | `common_map_focusButton` | `CommonWidgetKeys.mapFocusButton` |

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
| Tab by id ("home", "tripHistory", "profile") | `AppBottomNavBar` | tap | `common_bottomNav_tab_<id>` | `CommonWidgetKeys.bottomNavTab(String id)` |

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

## Splash

### Splash

`lib/features/splash/presentation/screens/splash_screen.dart`

| Widget (element) | Type | Action | Key | Dart |
|---|---|---|---|---|
| Page root | `Scaffold` | wait | `splash_splash_page` | `SplashWidgetKeys.page` |
| Logo, read by screen readers as the app name | `Semantics` | read | `splash_splash_appNameText` | `SplashWidgetKeys.appNameText` |
