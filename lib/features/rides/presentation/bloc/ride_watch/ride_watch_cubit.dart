import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_update.dart';
import '../../../domain/use_cases/ride_updates_use_case.dart';

part 'ride_watch_state.dart';

/// The ride on an open ride screen, kept in step with pushes about it: a
/// change replaces it, a cancel or reassign marks it [RideWatchState.removed].
// cache: off — holds the ride passed in by the screen; the ride itself is cached in the Upcoming list
class RideWatchCubit extends Cubit<RideWatchState> {
  RideWatchCubit({required Ride ride, required RideUpdatesUseCase rideUpdates})
    : super(RideWatchState(ride: ride)) {
    _updatesSub = rideUpdates.updatesFor(ride.id).listen(_onUpdate);
  }

  late final StreamSubscription<RideUpdate> _updatesSub;

  void _onUpdate(RideUpdate update) {
    if (state.removed != null) return;
    switch (update) {
      case RideRemoved(:final reason):
        emit(RideWatchState(ride: state.ride, removed: reason));
      case RideChanged(:final ride):
        emit(RideWatchState(ride: ride.withListDetailsFrom(state.ride)));
    }
  }

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    return super.close();
  }
}
