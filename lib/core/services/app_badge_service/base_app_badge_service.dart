/// The number on the launcher icon. It mirrors the server's unread
/// notification count and never keeps a count of its own.
/// Resolve with `getIt<BaseAppBadgeService>()`.
abstract interface class BaseAppBadgeService {
  /// Shows [unreadCount] on the icon, or clears it when zero or less.
  Future<void> sync(int unreadCount);

  /// Removes the number (e.g. on logout).
  Future<void> clear();
}
