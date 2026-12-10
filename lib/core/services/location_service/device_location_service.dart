import 'package:location/location.dart';

import '../../localization/app_l10n.dart';
import '../logger_service/logger_service.dart';
import '../permission_service.dart';
import 'base_location_service.dart';
import 'geo_point.dart';

/// [BaseLocationService] backed by the `location` package (background mode
/// through its foreground service).
/// A permanently denied permission offers to open the app settings through
/// [PermissionService].
class DeviceLocationService implements BaseLocationService {
  DeviceLocationService(this._permissionService, {Location? location})
    : _location = location ?? Location();

  final PermissionService _permissionService;
  final Location _location;

  static const String _tag = 'Location';

  /// The open request, shared by concurrent callers (dashboard + map).
  Future<bool>? _permissionRequest;

  /// The last position read, shared by every screen (in memory only).
  GeoPoint? _last;

  @override
  Future<GeoPoint?> currentLocation() async {
    try {
      if (!await requestPermission()) return null;
      final data = await _location.getLocation();
      return _last = GeoPoint(data.latitude, data.longitude);
    } on Object catch (e, s) {
      AppLogger.warning(
        'Current location failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  @override
  Future<GeoPoint?> lastKnownLocation() async =>
      _last ?? await currentLocation();

  @override
  GeoPoint? get cachedLocation => _last;

  @override
  Stream<GeoPoint> positions({required double distanceFilter}) async* {
    if (!await requestPermission()) return;
    try {
      await _location.changeSettings(distanceFilter: distanceFilter);
    } on Object catch (e, s) {
      AppLogger.warning(
        'Location settings failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
    }
    yield* _location.onLocationChanged.map(
      (data) => _last = GeoPoint(data.latitude, data.longitude),
    );
  }

  @override
  Future<bool> setBackgroundMode({required bool enabled}) async {
    try {
      if (enabled) {
        // Android only (a no-op elsewhere): the foreground service's
        // notification. TODO(icon): notification small icon; the plugin's
        // default shows until one is provided (`iconName`).
        await _location.changeNotificationOptions(
          channelName: appL10n.kLocationSharingChannel,
          title: appL10n.kLocationSharingTitle,
          subtitle: appL10n.kLocationSharingSubtitle,
          onTapBringToFront: true,
        );
      }
      // A foreground service needs only the "while in use" permission, so
      // never ask for "all the time".
      final on = await _location.enableBackgroundMode(
        enable: enabled,
        requireBackgroundPermission: false,
      );
      return on == enabled;
    } on Object catch (e, s) {
      AppLogger.warning(
        'Background mode ${enabled ? 'on' : 'off'} failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  @override
  Future<bool> requestPermission() => _permissionRequest ??= _requestAccess()
      .whenComplete(() => _permissionRequest = null);

  @override
  Future<bool> requestPreciseAccuracy() async {
    try {
      var status = await _location.hasPermission();
      if (status != PermissionStatus.grantedLimited) {
        return status == PermissionStatus.granted;
      }
      // Android 12+ shows the upgrade dialog; iOS answers at once.
      status = await _location.requestPermission();
      if (status == PermissionStatus.grantedLimited &&
          await _permissionService.showOpenSettingsDialog(
            message: appL10n.kPreciseLocationMessage,
          )) {
        status = await _location.hasPermission();
      }
      return status == PermissionStatus.granted;
    } on Object catch (e, s) {
      AppLogger.warning(
        'Precise location request failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  Future<bool> _requestAccess() async {
    try {
      if (!await _location.serviceEnabled() &&
          !await _location.requestService()) {
        return false;
      }
      return await _hasPermission();
    } on Object catch (e, s) {
      AppLogger.warning(
        'Location permission failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  Future<bool> _hasPermission() async {
    var status = await _location.hasPermission();
    if (status == PermissionStatus.denied) {
      status = await _location.requestPermission();
    }
    if (status == PermissionStatus.deniedForever &&
        await _permissionService.showOpenSettingsDialog(
          message: appL10n.kLocationPermissionMessage,
        )) {
      // Back from the settings: use what the user chose there.
      status = await _location.hasPermission();
    }
    return status == PermissionStatus.granted ||
        status == PermissionStatus.grantedLimited;
  }
}
