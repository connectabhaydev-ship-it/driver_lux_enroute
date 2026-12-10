import 'package:meta/meta.dart';

/// MQTT (realtime) values shared by the customer and driver apps: topic root,
/// client id, keep-alive and the reconnect backoff.
@immutable
abstract final class RealtimeConstants {
  const RealtimeConstants._();

  /// Every topic starts with `lux/{env}/` (`lux/error` has no env).
  static const String topicRoot = 'lux';

  /// Client id `lux-{myId}-{epoch ms}`: unique per connection, so two devices
  /// on one account never knock each other off.
  static const String clientIdPrefix = 'lux';

  static const Duration keepAlive = Duration(seconds: 30);

  /// No ping response for this long drops the socket (then a retry).
  static const Duration noResponseTimeout = Duration(seconds: 10);

  /// Backoff: 1 s, 2 s, 4 s … capped at 30 s, ±20 % jitter. An auth
  /// rejection waits the cap.
  static const Duration baseRetryDelay = Duration(seconds: 1);
  static const Duration maxRetryDelay = Duration(seconds: 30);
  static const double retryJitter = 0.2;

  /// The attempt counter stops here; the delay is already capped by then.
  static const int maxRetryAttempt = 10;

  /// Back from the background after this long: the socket may be dead
  /// (keep-alive 30 s), so a fresh connection is made.
  static const Duration resumeReconnectAfter = Duration(seconds: 20);

  /// A Wi-Fi ↔ mobile switch reconnects after this quiet period (the old
  /// socket may be dead but still read as connected).
  static const Duration networkChangeDebounce = Duration(seconds: 1);

  /// The driver's location is published this often on a ride (driving to
  /// the pickup or on the trip), also every
  /// `AppConstants.rideTrailDistanceFilter` metres moved.
  static const Duration locationTripInterval = Duration(seconds: 4);

  /// … and this often while online with no ride. Dispatch ignores a driver
  /// silent for 15 minutes, so idle updates never stop.
  static const Duration locationIdleInterval = Duration(seconds: 20);

  /// While publishing fails, the location goes over REST at most this often.
  static const Duration locationRestFallbackInterval = Duration(seconds: 60);

  /// A fix less accurate than this (metres) doesn't move the driver's car
  /// on Active Ride (the customer app drops it too).
  static const double maxFixAccuracyMeters = 50;

  /// A speed at or below this (m/s) is standing still: the car settles
  /// instead of gliding and keeps its heading.
  static const double stoppedSpeedMetersPerSecond = 0.5;
}
