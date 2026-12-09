import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/services/location_service/geo_point.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/use_cases/rides_use_case.dart';

part 'ride_progress_state.dart';

/// Moves an accepted ride through its steps on Active Ride
/// (`PUT /api/booking/ride/current/status`): `scheduled` → `enRoute` →
/// `arrived` → `onTrip` → `completed`, one step at a time. The ride on
/// screen is updated from the answer, never refetched.
// cache: off — the ride lives in the cached Upcoming list (kept in step through RideArgs.onProgress); the trip's GPS trail is cached by RideTrackingCubit
class RideProgressCubit extends Cubit<RideProgressState> {
  RideProgressCubit({required Ride ride, required RidesUseCase ridesUseCase})
    : _rides = ridesUseCase,
      super(RideProgressState(ride: ride));

  final RidesUseCase _rides;

  /// Shows [ride] as the server now holds it (a push: extended hours, new
  /// destination), keeping the step and its answer so nothing re-toasts.
  /// Ignored while a step is being sent: its answer brings the ride.
  void sync(Ride ride) {
    if (state.apiStatus.isLoading) return;
    emit(
      RideProgressState(
        ride: ride.withListDetailsFrom(state.ride),
        step: state.step,
        apiStatus: state.apiStatus,
        errorMessage: state.errorMessage,
        successMessage: state.successMessage,
      ),
    );
  }

  /// Sends the ride's next step; `completed` carries the trip's [trail].
  Future<void> advance({List<GeoPoint> trail = const []}) async {
    final next = state.ride.status?.next;
    if (next == null || state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(
      RideProgressState(
        ride: state.ride,
        step: next,
        apiStatus: ApiStatus.loading,
      ),
    );
    final result = await _rides.moveTo(state.ride, next, trail: trail);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        // A cancelled request is not an error.
        RideProgressState(
          ride: state.ride,
          step: next,
          apiStatus: e is RequestCancelledException
              ? ApiStatus.initial
              : ApiStatus.error,
          errorMessage: e is RequestCancelledException ? null : e.toString(),
        ),
      ),
      (answer) {
        // The booking as the server now holds it (topped up with the
        // list-only details), else the ride as it was; on the new step.
        final ride = answer.ride?.withListDetailsFrom(state.ride) ?? state.ride;
        emit(
          RideProgressState(
            ride: ride.status == next ? ride : ride.withStatus(next),
            step: next,
            apiStatus: ApiStatus.success,
            successMessage: answer.message,
          ),
        );
      },
    );
  }
}
