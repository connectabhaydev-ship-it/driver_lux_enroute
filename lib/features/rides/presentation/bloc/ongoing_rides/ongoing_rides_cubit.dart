import 'dart:async';

import 'package:dartz/dartz.dart';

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

  /// Shows the rides under way that [upcoming] already knows (it gets every
  /// step and push at once, and is cached), so a ride just started is here
  /// before the reload answers. Keeps the own cache while [upcoming] has
  /// nothing loaded.
  void showKnown(RideListState upcoming) {
    if (upcoming.rides == null) return;
    final rides = upcoming.underway;
    emit(state.copyWith(rides: rides, totalCount: rides.length));
  }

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
