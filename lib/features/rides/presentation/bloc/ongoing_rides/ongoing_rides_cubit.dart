import 'dart:async';
import 'dart:math' as math;

import 'package:dartz/dartz.dart';

import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_page.dart';
import '../../../domain/entities/ride_update.dart';
import '../../../domain/use_cases/ride_updates_use_case.dart';
import '../../../domain/use_cases/rides_use_case.dart';
import '../ride_list/ride_list_cubit.dart';

/// The Ongoing Rides page: only rides under way (`time=present`: on the way,
/// arrived, on trip), paged and cached by [RideListCubit]. Pushes keep it in
/// step while the page is open.
class OngoingRidesCubit extends RideListCubit {
  OngoingRidesCubit({
    required RidesUseCase ridesUseCase,
    required RideUpdatesUseCase rideUpdates,
  }) : _rides = ridesUseCase {
    _updatesSub = rideUpdates.updates.listen(applyUpdate);
  }

  final RidesUseCase _rides;
  late final StreamSubscription<RideUpdate> _updatesSub;

  @override
  Future<Either<Exception, RidePage>> fetchPage({int offset = 0}) =>
      _rides.getOngoing(offset: offset);

  /// Merges the rides under way that [upcoming] already knows into the own
  /// cache, so a ride just started (or moved a step) is here before the reload
  /// answers. Never drops a cached ride: [upcoming] is a cache too and may not
  /// hold them all, and a shorter list would grow back on the reload.
  void showKnown(RideListState upcoming) {
    final known = {for (final r in upcoming.underway) r.id: r};
    if (known.isEmpty) return;
    final cached = state.rides ?? const <Ride>[];
    final rides = [for (final r in cached) known.remove(r.id) ?? r];
    // New ones go where the server will put them: soonest pickup first.
    if (known.isNotEmpty) {
      rides
        ..addAll(known.values)
        ..sort(_byPickup);
    }
    emit(
      state.copyWith(
        rides: rides,
        totalCount: math.max(state.totalCount, rides.length),
      ),
    );
  }

  static int _byPickup(Ride a, Ride b) =>
      switch ((a.scheduledAt, b.scheduledAt)) {
        (final x?, final y?) => x.compareTo(y),
        (null, null) => 0,
        (null, _) => 1,
        (_, null) => -1,
      };

  /// The list shown so far, then always a silent reload: nothing updates it while
  /// the page is closed, so the cache may hold rides that ended since.
  @override
  Future<void> load() => refresh();

  /// A new offer or a scheduled ride never shows here.
  @override
  void applyUpdate(RideUpdate update) {
    if (update case RideChanged(:final ride) when !ride.isInProgress) {
      return remove(ride.id);
    }
    super.applyUpdate(update);
  }

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    return super.close();
  }
}
