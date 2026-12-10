/// Result of the launch version check (`GET /api/version/check`).
enum AppUpdateType {
  /// Up to date (or the check failed): nothing to show.
  none,

  /// A newer version exists: dismissible prompt (Update Now / Update Later).
  optional,

  /// This version is no longer supported: blocking prompt, store only.
  force;

  /// From the API's `forceUpdate` / `optionalUpdate` flags; force wins.
  static AppUpdateType fromFlags({
    required bool forceUpdate,
    required bool optionalUpdate,
  }) => forceUpdate
      ? AppUpdateType.force
      : optionalUpdate
      ? AppUpdateType.optional
      : AppUpdateType.none;

  bool get hasUpdate => this != AppUpdateType.none;
  bool get isForce => this == AppUpdateType.force;
}
