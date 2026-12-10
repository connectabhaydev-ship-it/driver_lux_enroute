import 'app_role.dart';

/// The version API's `appType`: one per store listing (platform × app).
enum AppVersionPlatform {
  android('android'),
  ios('ios'),
  androidDriver('androidD'),
  iosDriver('iosD');

  const AppVersionPlatform(this.apiKey);

  /// The `appType` value sent to `/api/version/check`.
  final String apiKey;

  /// The listing for [role] on iOS ([isIos]) or Android.
  static AppVersionPlatform of({required AppRole role, required bool isIos}) =>
      switch ((role, isIos)) {
        (AppRole.customer, false) => AppVersionPlatform.android,
        (AppRole.customer, true) => AppVersionPlatform.ios,
        (AppRole.driver, false) => AppVersionPlatform.androidDriver,
        (AppRole.driver, true) => AppVersionPlatform.iosDriver,
      };
}
