import '../entities/ride_update.dart';

/// Changes to the driver's rides announced by pushes.
abstract class RideUpdatesRepository {
  /// Each change, as it is known.
  Stream<RideUpdate> get updates;

  /// True once after a ride push arrived while nothing listened to
  /// [updates] (e.g. the push that launched the app): the ride list should
  /// reload.
  bool takeMissed();
}
