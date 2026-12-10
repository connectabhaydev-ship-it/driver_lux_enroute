import 'package:meta/meta.dart';

import '../../enums/app_visibility.dart';
import '../location_service/location_fix.dart';

/// The payload on `lux/{env}/driverLocation/{driverId}`: one [fix] of the
/// driver, with the trip it belongs to and whether the app is on screen.
/// Fields the device didn't report (heading, speed, accuracy) are left out.
@immutable
class DriverLocationUpdate {
  const DriverLocationUpdate({
    required this.driverId,
    required this.fix,
    required this.appState,
    this.bookingId = '',
  });

  final String driverId;
  final LocationFix fix;

  /// The driver's active booking, or `''` when none.
  final String bookingId;

  final AppVisibility appState;

  /// The MQTT payload.
  Map<String, dynamic> toJson() => {'driverId': driverId, ...toProfileJson()};

  /// The `PUT /api/driver` body (the REST fallback): the same fields
  /// without `driverId`, which the token already names.
  Map<String, dynamic> toProfileJson() => {
    'currentLocation': fix.point.toLatLng(),
    'heading': ?fix.heading,
    'speed': ?fix.speed,
    'accuracy': ?fix.accuracy,
    'recordedAt': fix.recordedAt.millisecondsSinceEpoch,
    'bookingId': bookingId,
    'isMock': fix.isMock,
    'appState': appState.apiValue,
  };
}
