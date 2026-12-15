/// Where a permission the app needs stands.
enum PermissionAccess {
  granted,

  /// Location (GPS) is switched off for the whole device.
  serviceOff,

  /// Not granted; the system prompt may still show.
  askable,

  /// Refused for good: only the app settings can turn it on.
  blocked;

  bool get isGranted => this == granted;
}
