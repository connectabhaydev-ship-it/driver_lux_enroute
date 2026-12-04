/// Key-value storage contract. Use through `getIt<BaseStorageService>()` (or
/// the `storageService` shortcut) so the backend can be swapped.
///
/// - **local**: non-sensitive flags and preferences (synchronous reads).
/// - **secure**: tokens and anything sensitive (Keychain / Keystore).
/// - **screen cache**: HydratedBloc's cached screen data (offline-first).
///
/// Implementation: [HiveStorageService]. Keys live in `KeyConstants`.
abstract interface class BaseStorageService {
  // ── Local ──
  Future<void> setString(String key, String value);
  String? getString(String key);

  Future<void> setStringList(String key, List<String> value);
  List<String>? getStringList(String key);

  Future<void> setBool(String key, {required bool value});
  bool? getBool(String key);

  Future<void> setInt(String key, int value);
  int? getInt(String key);

  Future<void> setDouble(String key, double value);
  double? getDouble(String key);

  bool containsLocal(String key);
  Future<void> removeLocal(String key);
  Future<void> clearLocal();

  // ── Secure ──
  Future<void> setSecureString(String key, String value);

  /// Null if missing or if the keystore entry was invalidated.
  Future<String?> getSecureString(String key);
  Future<void> removeSecure(String key);
  Future<void> clearSecure();

  // ── Screen-data cache (HydratedBloc) ──

  /// Clears every feature bloc's cached screen data. Theme / locale
  /// (preferences storage) are kept.
  Future<void> clearScreenCache();

  // ── Logout / reset ──

  /// Tokens + cached screen data. Device preferences in local are kept.
  /// Call from `AuthService.clearSession()`.
  Future<void> clearUserData();

  /// Local + secure + cached data (full reset).
  Future<void> clearAll();
}
