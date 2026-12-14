import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../domain/entities/ride.dart';
import '../../../domain/entities/ride_assignment_result.dart';
import '../../../domain/entities/ride_update.dart';
import '../../../domain/use_cases/ride_updates_use_case.dart';
import '../../../domain/use_cases/rides_use_case.dart';

part 'ride_assignment_state.dart';

/// The driver's answer on a ride (`PUT /api/booking/driver/assignment/status`):
/// accept or reject an open offer, or cancel an accepted ride. One at a time.
///
/// The server refusing an answer on an open offer means the offer is gone: the
/// ride is removed like a cancellation, so every screen showing it closes or
/// drops it, without a refetch. A 409 with an offer `code` (`OFFER_TAKEN`,
/// `OFFER_EXPIRED`, `OFFER_WITHDRAWN`) gives the reason and the text to show
/// (`data`); any other refusal is [RideRemovalReason.unavailable].
// cache: off — one-off action, nothing to persist
class RideAssignmentCubit extends Cubit<RideAssignmentState> {
  RideAssignmentCubit({
    required RidesUseCase ridesUseCase,
    required RideUpdatesUseCase rideUpdates,
  }) : _rides = ridesUseCase,
       _updates = rideUpdates,
       super(const RideAssignmentState());

  final RidesUseCase _rides;
  final RideUpdatesUseCase _updates;

  /// The server answered and said no (not a transport failure).
  static bool _isRefusal(Exception e) =>
      e is BadRequestException ||
      e is ForbiddenException ||
      e is NotFoundException ||
      e is ConflictException ||
      e is ValidationException;

  /// The offer is gone when the server says so (a 409 offer `code`) or
  /// refuses the answer on an open offer; null for any other failure.
  static RideRemoved? _offerGone(Ride ride, Exception e) {
    final reason = e is ConflictException
        ? RideRemovalReason.fromOfferCode(e.code)
        : null;
    if (reason != null) {
      final message = e.toString();
      return RideRemoved(
        ride.id,
        reason,
        message: message.isEmpty ? null : message,
      );
    }
    return ride.isRequest && _isRefusal(e)
        ? RideRemoved(ride.id, RideRemovalReason.unavailable)
        : null;
  }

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
      (e) {
        // A cancelled request is not an error.
        if (e is RequestCancelledException) {
          return emit(const RideAssignmentState());
        }
        final gone = _offerGone(ride, e);
        emit(
          RideAssignmentState(
            ride: ride,
            action: action,
            apiStatus: ApiStatus.error,
            errorMessage: e.toString(),
            gone: gone,
          ),
        );
        if (gone != null) _updates.publish(gone);
      },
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
