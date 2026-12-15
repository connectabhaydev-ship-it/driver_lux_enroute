import '../../enums/permission_access.dart';
import 'geo_point.dart';
import 'location_fix.dart';

/// The device's position. Resolve with `getIt<BaseLocationService>()`.
abstract interface class BaseLocationService {
  /// Current position, asking for the location permission (and to turn
  /// location on) when needed. Null when the user says no or it fails.
  Future<GeoPoint?> currentLocation();

  /// The last position read this session (e.g. by Home), so other screens
  /// don't read the device again; reads [currentLocation] when there is none.
  Future<GeoPoint?> lastKnownLocation();

  /// The last position read this session, without reading the device; null
  /// when none was read yet. Lets a map open straight on it.
  GeoPoint? get cachedLocation;

  /// [cachedLocation] with its reading details (heading, speed, time …).
  LocationFix? get cachedFix;

  /// Reads the device once, without asking for anything (no permission or
  /// settings dialogs, safe in the background); null when it can't.
  Future<LocationFix?> readFix();

  /// The device's position as it moves, at least [distanceFilter] metres
  /// apart (also in the background while [setBackgroundMode] is on). Asks
  /// for nothing: ends at once when location can't be read ([access]).
  /// Cancel the subscription to stop.
  Stream<GeoPoint> positions({required double distanceFilter});

  /// [positions] with each reading's details (heading, speed, time …).
  Stream<LocationFix> fixes({required double distanceFilter});

  /// Asks to turn location on and for the permission when needed, one dialog
  /// only: the explained prompt, or the settings when it was refused for good
  /// before. True when location can be read. For the dashboard; nothing that
  /// merely reads the position may call it.
  /// Concurrent callers share one request, so dialogs never stack.
  Future<bool> requestPermission();

  /// Whether location can be read now; asks for nothing.
  Future<PermissionAccess> access();

  /// Asks with the system prompts only (turn location on, then the
  /// permission), for callers that explain it themselves.
  Future<PermissionAccess> prompt();

  /// Live tracking needs the precise position: when only approximate
  /// access is granted, asks again (Android's "change to precise" dialog),
  /// then offers the settings. True when the access is precise. Call it
  /// after [requestPermission], from the foreground only.
  Future<bool> requestPreciseAccuracy();

  /// Keeps [positions] running while the app is in the background: an
  /// Android foreground service with a notification, iOS background
  /// updates (with the "while in use" permission only). Ask for the
  /// permission first. True when the mode is now as asked.
  Future<bool> setBackgroundMode({required bool enabled});
}
