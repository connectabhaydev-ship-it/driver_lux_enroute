part of 'ride_progress_cubit.dart';

@immutable
class RideProgressState extends Equatable {
  const RideProgressState({
    required this.ride,
    this.step,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
  });

  /// The ride as it now stands (after a success, on its new status).
  final Ride ride;

  /// The status last sent (or being sent).
  final BookingStatus? step;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  /// The step the main button sends next; null once the ride can't move on.
  BookingStatus? get nextStep => ride.status?.next;

  @override
  List<Object?> get props => [
    ride,
    step,
    apiStatus,
    errorMessage,
    successMessage,
  ];
}
