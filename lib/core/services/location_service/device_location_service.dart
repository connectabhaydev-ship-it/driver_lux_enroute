import 'package:location/location.dart';

import '../../../generated/assets.gen.dart';
import '../../enums/driver_permission.dart';
import '../../enums/permission_access.dart';
import '../../localization/app_l10n.dart';
import '../../widgets/universal_image.dart';
import '../logger_service/logger_service.dart';
import '../permission_service.dart';
import 'base_location_service.dart';
import 'geo_point.dart';
import 'location_fix.dart';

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

  /// The last reading, shared by every screen (in memory only).
  LocationFix? _last;

  @override
  Future<GeoPoint?> currentLocation() async {
    try {
      if (!await requestPermission()) return null;
      return _remember(await _location.getLocation()).point;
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
      _last?.point ?? await currentLocation();

  @override
  GeoPoint? get cachedLocation => _last?.point;

  @override
  LocationFix? get cachedFix => _last;

  @override
  Future<LocationFix?> readFix() async {
    try {
      if (!(await access()).isGranted) return null;
      return _remember(await _location.getLocation());
    } on Object catch (e, s) {
      AppLogger.warning(
        'Reading location failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  @override
  Stream<GeoPoint> positions({required double distanceFilter}) =>
      fixes(distanceFilter: distanceFilter).map((fix) => fix.point);

  @override
  Stream<LocationFix> fixes({required double distanceFilter}) async* {
    if (!(await access()).isGranted) return;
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
    await for (final data in _location.onLocationChanged) {
      yield _remember(data);
    }
  }

  /// Stores [data] as the last reading.
  LocationFix _remember(LocationData data) {
    final time = data.time;
    return _last = LocationFix(
      point: GeoPoint(data.latitude, data.longitude),
      recordedAt: time == null || time <= 0
          ? DateTime.now()
          : DateTime.fromMillisecondsSinceEpoch(time.round()),
      // iOS reports -1 (and Android 0 with no bearing) when unknown.
      heading: _validOrNull(data.heading, allowZero: (data.speed ?? 0) > 0),
      speed: _validOrNull(data.speed),
      accuracy: _validOrNull(data.accuracy, allowZero: false),
      isMock: data.isMock ?? false,
    );
  }

  /// Null for a missing, negative or non-finite reading: a NaN would also
  /// break the JSON of the published location.
  static double? _validOrNull(double? value, {bool allowZero = true}) =>
      value == null ||
          !value.isFinite ||
          value < 0 ||
          (!allowZero && value == 0)
      ? null
      : value;

  @override
  Future<bool> setBackgroundMode({required bool enabled}) async {
    try {
      if (enabled) {
        // Android only (a no-op elsewhere): the foreground service's
        // notification, with the monochrome status-bar icon.
        await _location.changeNotificationOptions(
          channelName: appL10n.kLocationSharingChannel,
          title: appL10n.kLocationSharingTitle,
          subtitle: appL10n.kLocationSharingSubtitle,
          iconName: 'ic_notification',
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
            title: appL10n.kTurnOnPreciseLocation,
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

  @override
  Future<PermissionAccess> access() => _readAccess(() async {
    if (!await _location.serviceEnabled()) return PermissionAccess.serviceOff;
    return _accessOf(await _location.hasPermission());
  });

  @override
  Future<PermissionAccess> prompt() => _readAccess(() async {
    if (!await _location.serviceEnabled() &&
        !await _location.requestService()) {
      return PermissionAccess.serviceOff;
    }
    final status = await _location.hasPermission();
    return _accessOf(
      status == PermissionStatus.denied
          ? await _location.requestPermission()
          : status,
    );
  });

  Future<PermissionAccess> _readAccess(
    Future<PermissionAccess> Function() read,
  ) async {
    try {
      return await read();
    } on Object catch (e, s) {
      AppLogger.warning(
        'Location access check failed',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return PermissionAccess.askable;
    }
  }

  static PermissionAccess _accessOf(PermissionStatus status) =>
      switch (status) {
        PermissionStatus.granted ||
        PermissionStatus.grantedLimited => PermissionAccess.granted,
        PermissionStatus.denied => PermissionAccess.askable,
        PermissionStatus.deniedForever => PermissionAccess.blocked,
      };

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
      // Why first, then the system prompt. Refused: no settings dialog on
      // top; a ride step asks again (`BaseDriverPermissionService`).
      await _permissionService.explain(
        icon: UniversalImage(path: Assets.svgs.locationPin.path),
        title: DriverPermission.location.title(appL10n),
        message: DriverPermission.location.message(appL10n),
      );
      status = await _location.requestPermission();
    } else if (status == PermissionStatus.deniedForever &&
        await _permissionService.showOpenSettingsDialog(
          title: DriverPermission.location.title(appL10n),
          message: DriverPermission.location.settingsMessage(appL10n),
        )) {
      // Back from the settings: use what the user chose there.
      status = await _location.hasPermission();
    }
    return status == PermissionStatus.granted ||
        status == PermissionStatus.grantedLimited;
  }
}
