import 'dart:async';

import '../../constants/app_constants.dart';
import '../../constants/realtime_constants.dart';
import '../../enums/app_visibility.dart';
import '../../enums/realtime_qos.dart';
import '../../network/constants/api_endpoints.dart';
import '../../network/dio/api_service.dart';
import '../../utils/geo_utils.dart';
import '../auth_service/base_auth_service.dart';
import '../location_service/base_location_service.dart';
import '../location_service/location_fix.dart';
import '../logger_service/app_logger.dart';
import 'base_location_sharing.dart';
import 'base_realtime_service.dart';
import 'driver_location_update.dart';

/// Shares the signed-in driver's position, so dispatch offers nearby rides
/// and the rider follows the car:
/// - `lux/{env}/driverLocation/{driverId}` ([DriverLocationUpdate], QoS 0,
///   retained): on a ride ([bookingId] set) every
///   [RealtimeConstants.locationTripInterval] and on each fix (every
///   [AppConstants.rideTrailDistanceFilter] metres); idle every
///   [RealtimeConstants.locationIdleInterval], also in the background (location background mode). Standing
///   still, the device is read again so `recordedAt` stays fresh;
/// - a failed publish (offline, no broker) falls back to `PUT /api/driver`
///   with the same fields ([DriverLocationUpdate.toProfileJson]), at most every
///   [RealtimeConstants.locationRestFallbackInterval];
/// - [stop] clears the retained topic, so a signed-out driver isn't shown.
///
/// Started and stopped by `RealtimeConnectionManager` with the session.
/// Never logs coordinates.
class DriverLocationPublisher implements BaseLocationSharing {
  DriverLocationPublisher(
    this._realtime,
    this._location,
    this._auth,
    this._api,
  );

  final BaseRealtimeService _realtime;
  final BaseLocationService _location;
  final BaseAuthService _auth;
  final ApiService _api;

  static const String _tag = 'DriverLocation';

  StreamSubscription<LocationFix>? _positions;
  Timer? _heartbeat;
  LocationFix? _latest;
  String _bookingId = '';
  AppVisibility _appState = AppVisibility.foreground;
  bool _reading = false;
  String? _driverId;
  DateTime? _lastRestAt;
  bool _restInFlight = false;

  bool get isRunning => _driverId != null;

  @override
  String get bookingId => _bookingId;

  @override
  set bookingId(String id) {
    if (id == _bookingId) return;
    _bookingId = id;
    if (isRunning) {
      _schedule();
      _publish();
    }
  }

  /// Whether the app is on screen; sent with each fix.
  set appState(AppVisibility state) => _appState = state;

  /// Starts sharing for the signed-in driver (no-op when running or signed
  /// out). Asks for no permission (it runs at launch, the dashboard asks):
  /// [resume] and the heartbeat follow once it is granted.
  Future<void> start() async {
    final driverId = _auth.userId;
    if (isRunning || driverId == null || driverId.isEmpty) return;
    _driverId = driverId;
    AppLogger.info('Started', tag: _tag);
    _schedule();
    await _follow();
  }

  /// Back in the foreground: follows the position again if it stopped (the
  /// permission was refused or location turned off) and can be read now. Asks
  /// for nothing: closing a system prompt also resumes the app, so asking here
  /// would open a second dialog over the one being answered.
  Future<void> resume() async {
    if (!isRunning || _positions != null) return;
    await _follow();
  }

  /// Stops sharing and clears the retained location (call before the
  /// realtime connection closes).
  Future<void> stop() async {
    final driverId = _driverId;
    if (driverId == null) return;
    _driverId = null;
    _heartbeat?.cancel();
    _heartbeat = null;
    _latest = null;
    _bookingId = '';
    _lastRestAt = null;
    _realtime.clearRetained(_realtime.topics.driverLocation(driverId));
    AppLogger.info('Stopped', tag: _tag);
    await _positions?.cancel();
    _positions = null;
    await _location.setBackgroundMode(enabled: false);
  }

  Future<void> _follow() async {
    if (!(await _location.access()).isGranted || !isRunning) return;
    if (_positions != null) return;
    await _location.setBackgroundMode(enabled: true);
    // Signed out while the mode was switching on: switch it off again.
    if (!isRunning) {
      await _location.setBackgroundMode(enabled: false);
      return;
    }
    if (_positions != null) return;
    // Same filter as the trip trail: the plugin's settings are shared.
    _positions = _location
        .fixes(distanceFilter: AppConstants.rideTrailDistanceFilter)
        .listen(
          (fix) {
            final first = _latest == null;
            _latest = fix;
            // Idle, the heartbeat alone sends (every 20 m is too often).
            if (first || _bookingId.isNotEmpty) _publish();
          },
          onError: (Object e, StackTrace s) => AppLogger.warning(
            'Position updates failed',
            tag: _tag,
            error: e,
            stackTrace: s,
          ),
          onDone: () => _positions = null,
        );
  }

  Duration get _interval => _bookingId.isEmpty
      ? RealtimeConstants.locationIdleInterval
      : RealtimeConstants.locationTripInterval;

  /// (Re)starts the heartbeat at the ride or idle pace.
  void _schedule() {
    _heartbeat?.cancel();
    _heartbeat = Timer.periodic(_interval, (_) => unawaited(_onHeartbeat()));
  }

  /// No fix for a whole interval (standing still): reads the device again,
  /// so the time sent stays fresh; the last fix when that fails.
  Future<void> _onHeartbeat() async {
    // Allowed since: on screen only, as Android starts no location service
    // from the background.
    if (_appState == AppVisibility.foreground) await resume();
    final last = _latest ?? _location.cachedFix;
    final stale =
        last == null || DateTime.now().difference(last.recordedAt) >= _interval;
    if (stale && !_reading) {
      _reading = true;
      try {
        final fix = await _location.readFix();
        if (fix != null) _latest = fix;
      } on Object catch (e) {
        // Runs unawaited from a timer: a failed read must not escape.
        AppLogger.warning('Location read failed: ${e.runtimeType}', tag: _tag);
      } finally {
        _reading = false;
      }
    }
    _publish();
  }

  /// Sends the latest fix.
  void _publish() {
    final driverId = _driverId;
    final fix = _latest ?? _location.cachedFix;
    // A `0,0` / NaN reading would put the driver off Africa for dispatch
    // and riders (and NaN can't be sent as JSON).
    if (driverId == null || fix == null || !GeoUtils.isValid(fix.point)) {
      return;
    }
    final update = DriverLocationUpdate(
      driverId: driverId,
      fix: fix,
      bookingId: _bookingId,
      appState: _appState,
    );
    final sent = _realtime.publish(
      _realtime.topics.driverLocation(driverId),
      update.toJson(),
      qos: RealtimeQos.atMostOnce,
      retain: true,
    );
    if (!sent) unawaited(_sendOverRest(update));
  }

  Future<void> _sendOverRest(DriverLocationUpdate update) async {
    final now = DateTime.now();
    final last = _lastRestAt;
    if (_restInFlight ||
        (last != null &&
            now.difference(last) <
                RealtimeConstants.locationRestFallbackInterval)) {
      return;
    }
    _restInFlight = true;
    _lastRestAt = now;
    try {
      await _api.putApiService(
        url: ApiEndpoints.updateProfile,
        body: update.toProfileJson(),
      );
      AppLogger.debug('Sent over REST', tag: _tag);
    } on Object catch (e) {
      AppLogger.debug('REST fallback failed: ${e.runtimeType}', tag: _tag);
    } finally {
      _restInFlight = false;
    }
  }
}
