import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_update.dart';
import '../../../domain/use_cases/ride_updates_use_case.dart';
import '../ride_assignment/ride_assignment_cubit.dart';

part 'ride_offer_state.dart';

/// Which ride offer the dialog shows. Each offer ([Ride.offerKey]: the
/// booking and its dispatch round) is shown once, also across restarts: only
/// the keys already shown are cached. A later round of the same booking is a
/// new offer and shows again. Offers come from ride pushes and from each
/// Upcoming list load ([offerFromList]); those that arrive while one is open
/// wait for their turn.
class RideOfferCubit extends HydratedCubit<RideOfferState> {
  RideOfferCubit({required RideUpdatesUseCase rideUpdates})
    : _updates = rideUpdates,
      super(const RideOfferState()) {
    _updatesSub = _updates.offerUpdates.listen(_onUpdate);
  }

  final RideUpdatesUseCase _updates;
  late final StreamSubscription<RideUpdate> _updatesSub;

  /// Offers waiting for the open dialog to close, oldest first.
  final List<Ride> _waiting = [];

  void _onUpdate(RideUpdate update) {
    _waiting.removeWhere((ride) => ride.id == update.rideId);
    if (update is RideChanged) _queue(update.ride);
  }

  /// The Upcoming list was fetched: its open offers not shown yet get the
  /// dialog too (a later round whose push was missed or never sent).
  void offerFromList(List<Ride> rides) {
    for (final ride in rides) {
      if (!ride.isOpenRequest) continue;
      _waiting.removeWhere((r) => r.id == ride.id);
      _queue(ride);
    }
  }

  void _queue(Ride ride) {
    if (isClosed ||
        !ride.isOpenRequest ||
        state.seenOffers.contains(ride.offerKey)) {
      return;
    }
    _waiting.add(ride);
    if (state.offer == null) showNext();
  }

  /// The dialog closed: shows the next waiting offer that is still open.
  void showNext() {
    if (isClosed) return;
    while (_waiting.isNotEmpty) {
      final ride = _waiting.removeAt(0);
      if (!ride.isOpenRequest) continue;
      // Waiting may have outlived a dialog of the same offer.
      if (state.seenOffers.contains(ride.offerKey)) continue;
      final seen = [...state.seenOffers, ride.offerKey];
      final extra = seen.length - AppConstants.seenRideOffersLimit;
      emit(
        RideOfferState(
          offer: ride,
          seenOffers: extra > 0 ? seen.sublist(extra) : seen,
        ),
      );
      return;
    }
    emit(RideOfferState(seenOffers: state.seenOffers));
  }

  /// Passes the driver's answer on to the ride list, without a refetch.
  void applyAnswer(RideAssignmentState answer) {
    if (answer.updatedRide case final ride?) {
      _updates.publish(RideChanged(ride));
    }
  }

  /// The answer on [rideId] failed: the offer may have expired or been taken,
  /// so the ride is checked again (the dialog and the list follow).
  void recheck(String rideId) => _updates.recheck(rideId);

  @override
  RideOfferState? fromJson(Map<String, dynamic> json) {
    final keys = json['seenOffers'];
    return keys is List
        ? RideOfferState(seenOffers: keys.whereType<String>().toList())
        : null;
  }

  @override
  Map<String, dynamic>? toJson(RideOfferState state) => {
    'seenOffers': state.seenOffers,
  };

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    return super.close();
  }
}
