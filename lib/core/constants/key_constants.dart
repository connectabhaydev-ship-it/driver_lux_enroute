import 'package:meta/meta.dart';

/// Storage keys, storage folders, hero tags and other fixed identifiers.
@immutable
abstract final class KeyConstants {
  const KeyConstants._();

  // ── Secure storage keys ──

  /// Signed-in session (tokens + user) as JSON.
  static const String authSession = 'auth_session';

  /// Drop-offs of the rider's booked rides (JSON list), for suggestions.
  static const String recentDropOffs = 'recent_drop_offs';

  // ── Local storage keys ──

  /// Id of the local notification whose launch was last handled, so a
  /// stale launch on a later cold start isn't opened again.
  static const String lastOpenedNotificationId = 'last_opened_notification_id';

  // ── Local storage folders (under the app-support directory) ──

  /// Hive files backing `HiveStorageService` (local box).
  static const String hiveFolder = 'hive';

  /// HydratedBloc **cache**: feature blocs' screen data (offline-first).
  /// User data — cleared on logout.
  static const String hydratedCacheFolder = 'hydrated_cache';

  /// HydratedBloc **preferences**: theme, locale. Survives logout.
  static const String hydratedPreferencesFolder = 'hydrated_preferences';
}
