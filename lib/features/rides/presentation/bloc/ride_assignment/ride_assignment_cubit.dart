import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_assignment_result.dart';
import '../../../domain/use_cases/rides_use_case.dart';

part 'ride_assignment_state.dart';

/// The driver's answer on a ride (`PUT /api/booking/driver/assignment/status`):
/// accept or reject an open offer, or cancel an accepted ride. One at a time.
// cache: off — one-off action, nothing to persist
class RideAssignmentCubit extends Cubit<RideAssignmentState> {
  RideAssignmentCubit({required RidesUseCase ridesUseCase})
    : _rides = ridesUseCase,
      super(const RideAssignmentState());

  final RidesUseCase _rides;

  Future<void> accept(Ride ride) =>
      _update(ride, DriverStatus.accept, _rides.accept);

  Future<void> reject(Ride ride) =>
      _update(ride, DriverStatus.reject, _rides.reject);

  /// Gives [ride] up (an open offer is rejected, an accepted ride cancelled).
  Future<void> cancel(Ride ride) => _update(
    ride,
    ride.isRequest ? DriverStatus.reject : DriverStatus.cancel,
    _rides.cancel,
  );

  Future<void> _update(
    Ride ride,
    DriverStatus action,
    Future<Either<Exception, RideAssignmentResult>> Function(Ride ride) call,
  ) async {
    if (state.apiStatus.isLoading) return;
    // Clears old messages so a repeated one still toasts.
    emit(
      RideAssignmentState(
        ride: ride,
        action: action,
        apiStatus: ApiStatus.loading,
      ),
    );
    final result = await call(ride);
    if (isClosed) return;
    result.fold(
      (e) => emit(
        // A cancelled request is not an error.
        e is RequestCancelledException
            ? const RideAssignmentState()
            : RideAssignmentState(
                ride: ride,
                action: action,
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
      ),
      (answer) => emit(
        RideAssignmentState(
          // The booking as the server now holds it (it lacks the list-only
          // details, so those are kept), else the ride as sent.
          ride: answer.ride?.withListDetailsFrom(ride) ?? ride,
          action: action,
          apiStatus: ApiStatus.success,
          successMessage: answer.message,
        ),
      ),
    );
  }
}
