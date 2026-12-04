/// Facts about the installed app build. Resolve with
/// `getIt<BaseAppInfoService>()`; ready before the app starts.
abstract interface class BaseAppInfoService {
  /// App version from `pubspec.yaml` (e.g. `1.0.0`), sent to the API.
  String get version;
}
