import '../entities/ride_update.dart';
import '../repositories/ride_updates_repository.dart';

/// Ride changes from pushes, for the ride list and the open ride screen.
class RideUpdatesUseCase {
  RideUpdatesUseCase(this._repository);

  final RideUpdatesRepository _repository;

  Stream<RideUpdate> get updates => _repository.updates;

  /// Updates for [rideId] only.
  Stream<RideUpdate> updatesFor(String rideId) =>
      updates.where((update) => update.rideId == rideId);

  /// See [RideUpdatesRepository.offerUpdates].
  Stream<RideUpdate> get offerUpdates => _repository.offerUpdates;

  /// See [RideUpdatesRepository.publish].
  void publish(RideUpdate update) => _repository.publish(update);

  /// See [RideUpdatesRepository.recheck].
  void recheck(String rideId) => _repository.recheck(rideId);

  /// See [RideUpdatesRepository.takeMissed].
  bool takeMissed() => _repository.takeMissed();
}
