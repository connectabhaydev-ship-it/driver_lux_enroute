/// Facts about the installed app build. Resolve with
/// `getIt<BaseAppInfoService>()`; ready before the app starts.
abstract interface class BaseAppInfoService {
  /// App version from `pubspec.yaml` (e.g. `1.0.0`), sent to the API.
  String get version;

  /// Bundle ID (iOS) / application ID (Android) of this flavor, e.g.
  /// `com.luxenroute.driver.dev`.
  String get packageName;

  /// SHA-1 of the Android signing certificate (uppercase hex, no colons), or
  /// null on iOS or when it can't be read. Sent to Google as `X-Android-Cert`.
  String? get androidCertSha1;
}
