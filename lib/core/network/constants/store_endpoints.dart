import 'package:meta/meta.dart';

/// Store listing links for the update prompt. The IDs come from the app
/// build (`BaseAppInfoService.packageName`) and env (`APP_STORE_ID`).
@immutable
abstract final class StoreEndpoints {
  const StoreEndpoints._();

  /// Google Play listing of [packageName].
  static String playStore(String packageName) =>
      'https://play.google.com/store/apps/details?id=$packageName';

  /// App Store listing of the numeric [appStoreId].
  static String appStore(String appStoreId) =>
      'https://apps.apple.com/app/id$appStoreId';
}
