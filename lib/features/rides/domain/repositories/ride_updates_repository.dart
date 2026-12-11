import '../entities/ride_update.dart';

/// Changes to the driver's rides announced by pushes.
abstract class RideUpdatesRepository {
  /// Each change, as it is known.
  Stream<RideUpdate> get updates;

  /// The same changes for the ride offer dialog. Kept apart from [updates] so
  /// listening here doesn't count as the list being open ([takeMissed]).
  /// Offers that arrived while nothing listened (e.g. the push that launched
  /// the app) are fetched and sent once something does.
  Stream<RideUpdate> get offerUpdates;

  /// Sends a change the app made itself (the driver's answer) to every
  /// listener, without a fetch.
  void publish(RideUpdate update);

  /// Fetches [rideId] again and sends what the server now holds (e.g. after
  /// a failed answer: the offer may be gone).
  void recheck(String rideId);

  /// True once after a ride push arrived while nothing listened to
  /// [updates] (e.g. the push that launched the app): the ride list should
  /// reload.
  bool takeMissed();
}
