import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'base_storage_service.dart';

/// [BaseStorageService] backed by a **Hive** box (local) and
/// **FlutterSecureStorage** (secure), with HydratedBloc's storage as the
/// screen-data cache.
///
/// `Hive.init` runs in `bootstrap.dart`; [init] opens the box (done in DI).
class HiveStorageService implements BaseStorageService {
  HiveStorageService({
    FlutterSecureStorage? secureStorage,
    this._cacheStorage,
    this.boxName = defaultBoxName,
  }) : _secureStorage = secureStorage ?? const FlutterSecureStorage();

  static const String defaultBoxName = 'app_storage';

  final String boxName;
  final FlutterSecureStorage _secureStorage;
  final Storage? _cacheStorage;
  late final Box<Object> _box;

  Future<HiveStorageService> init() async {
    _box = await Hive.openBox<Object>(boxName);
    return this;
  }

  // ── Local (Hive) ──

  @override
  Future<void> setString(String key, String value) => _box.put(key, value);
  @override
  String? getString(String key) => _box.get(key) as String?;

  @override
  Future<void> setStringList(String key, List<String> value) =>
      _box.put(key, value);
  @override
  List<String>? getStringList(String key) =>
      (_box.get(key) as List<Object?>?)?.cast<String>();

  @override
  Future<void> setBool(String key, {required bool value}) =>
      _box.put(key, value);
  @override
  bool? getBool(String key) => _box.get(key) as bool?;

  @override
  Future<void> setInt(String key, int value) => _box.put(key, value);
  @override
  int? getInt(String key) => _box.get(key) as int?;

  @override
  Future<void> setDouble(String key, double value) => _box.put(key, value);
  @override
  double? getDouble(String key) => _box.get(key) as double?;

  @override
  bool containsLocal(String key) => _box.containsKey(key);
  @override
  Future<void> removeLocal(String key) => _box.delete(key);
  @override
  Future<void> clearLocal() async => _box.clear();

  // ── Secure ──

  @override
  Future<void> setSecureString(String key, String value) =>
      _secureStorage.write(key: key, value: value);

  /// Returns null if the key is missing. If the keystore entry was invalidated
  /// (e.g. after a device restore) secure storage is wiped and null returned.
  @override
  Future<String?> getSecureString(String key) async {
    try {
      return await _secureStorage.read(key: key);
    } on Exception {
      await clearSecure();
      return null;
    }
  }

  @override
  Future<void> removeSecure(String key) => _secureStorage.delete(key: key);
  @override
  Future<void> clearSecure() => _secureStorage.deleteAll();

  // ── Screen-data cache (HydratedBloc) ──

  /// Clears every feature bloc's cached screen data (default `HydratedBloc.storage`).
  /// Theme / locale live in the separate preferences storage and are kept.
  @override
  Future<void> clearScreenCache() =>
      (_cacheStorage ?? HydratedBloc.storage).clear();

  // ── Logout ──

  /// Everything tied to the signed-in user: tokens (secure) and cached screen
  /// data. Device preferences in the local box (e.g. onboarding seen) are kept.
  /// Call from `AuthService.clearSession()`.
  @override
  Future<void> clearUserData() =>
      Future.wait([clearSecure(), clearScreenCache()]);

  /// Clears local, secure and cached data (full reset).
  @override
  Future<void> clearAll() =>
      Future.wait([clearLocal(), clearSecure(), clearScreenCache()]);
}
