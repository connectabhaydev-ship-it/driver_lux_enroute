import 'dart:async';

import '../../constants/app_constants.dart';
import '../../constants/realtime_constants.dart';
import '../../enums/realtime_qos.dart';
import '../../network/constants/api_endpoints.dart';
import '../../network/dio/api_service.dart';
import '../../utils/json_utils.dart';
import '../auth_service/base_auth_service.dart';
import '../location_service/base_location_service.dart';
import '../location_service/geo_point.dart';
import '../logger_service/app_logger.dart';
import 'base_realtime_service.dart';

/// Shares the signed-in driver's position, so dispatch offers nearby rides
/// and the rider follows the car:
/// - `lux/{env}/driverLocation/{driverId}` every
///   [RealtimeConstants.locationPublishInterval] (QoS 0, retained), also in
///   the background (location background mode);
/// - a failed publish (offline, no broker) falls back to `PUT /api/driver`
///   with `currentLocation`, at most every
///   [RealtimeConstants.locationRestFallbackInterval];
/// - [stop] clears the retained topic, so a signed-out driver isn't shown.
///
/// Started and stopped by `RealtimeConnectionManager` with the session.
/// Never logs coordinates.
class DriverLocationPublisher {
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

  StreamSubscription<GeoPoint>? _positions;
  Timer? _heartbeat;
  GeoPoint? _latest;
  String? _driverId;
  DateTime? _lastRestAt;
  bool _restInFlight = false;

  bool get isRunning => _driverId != null;

  /// Starts sharing for the signed-in driver (no-op when running or signed
  /// out). Asks for the location permission; when refused, [resume] tries
  /// again.
  Future<void> start() async {
    final driverId = _auth.userId;
    if (isRunning || driverId == null || driverId.isEmpty) return;
    _driverId = driverId;
    AppLogger.info('Started', tag: _tag);
    _heartbeat = Timer.periodic(
      RealtimeConstants.locationPublishInterval,
      (_) => _publish(),
    );
    await _follow();
  }

  /// Back in the foreground: follows the position again if it stopped (the
  /// permission was refused or location turned off).
  Future<void> resume() async {
    if (isRunning && _positions == null) await _follow();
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
    _lastRestAt = null;
    _realtime.clearRetained(_realtime.topics.driverLocation(driverId));
    AppLogger.info('Stopped', tag: _tag);
    await _positions?.cancel();
    _positions = null;
    await _location.setBackgroundMode(enabled: false);
  }

  Future<void> _follow() async {
    if (!await _location.requestPermission() || !isRunning) return;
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
        .positions(distanceFilter: AppConstants.rideTrailDistanceFilter)
        .listen(
          (point) {
            final first = _latest == null;
            _latest = point;
            if (first) _publish();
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

  /// Sends the latest fix (the heartbeat re-sends it while standing still).
  void _publish() {
    final driverId = _driverId;
    final point = _latest ?? _location.cachedLocation;
    if (driverId == null || point == null) return;
    final sent = _realtime.publish(
      _realtime.topics.driverLocation(driverId),
      {
        'driverId': driverId,
        'currentLocation': point.toLatLng(),
        'sentAt': JsonUtils.toEpochSeconds(DateTime.now()),
      },
      qos: RealtimeQos.atMostOnce,
      retain: true,
    );
    if (!sent) unawaited(_sendOverRest(point));
  }

  Future<void> _sendOverRest(GeoPoint point) async {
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
        body: {'currentLocation': point.toLatLng()},
      );
      AppLogger.debug('Sent over REST', tag: _tag);
    } on Object catch (e) {
      AppLogger.debug('REST fallback failed: ${e.runtimeType}', tag: _tag);
    } finally {
      _restInFlight = false;
    }
  }
}
