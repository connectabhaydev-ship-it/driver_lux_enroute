import 'dart:async';

import 'package:driver_lux_enroute/features/rides/domain/entities/ride_update.dart';
import 'package:driver_lux_enroute/features/rides/domain/repositories/ride_updates_repository.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/ride_updates_use_case.dart';

/// Ride updates without pushes: [add] delivers one, [missed] is what
/// [takeMissed] answers once.
class FakeRideUpdatesRepository implements RideUpdatesRepository {
  FakeRideUpdatesRepository({this.missed = false});

  bool missed;
  final StreamController<RideUpdate> _updates =
      StreamController<RideUpdate>.broadcast(sync: true);

  void add(RideUpdate update) => _updates.add(update);

  @override
  Stream<RideUpdate> get updates => _updates.stream;

  @override
  bool takeMissed() {
    final was = missed;
    missed = false;
    return was;
  }
}

/// A [RideUpdatesUseCase] over [repo] (a fresh fake by default).
RideUpdatesUseCase fakeRideUpdates([FakeRideUpdatesRepository? repo]) =>
    RideUpdatesUseCase(repo ?? FakeRideUpdatesRepository());
