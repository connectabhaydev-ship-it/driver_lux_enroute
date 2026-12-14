part of 'ride_assignment_cubit.dart';

@immutable
class RideAssignmentState extends Equatable {
  const RideAssignmentState({
    this.ride,
    this.action,
    this.apiStatus = ApiStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.gone,
  });

  /// The ride being answered; after a success, the booking the server
  /// returned (e.g. `driverStatus: cancel`), else the ride as sent.
  final Ride? ride;

  /// What was sent: `accept`, `reject` or `cancel`.
  final DriverStatus? action;
  final ApiStatus apiStatus;
  final String? errorMessage;

  /// The server's readable message; empty when it sent only "Success".
  final String? successMessage;

  /// Set when the answer failed because the offer is gone (taken by another
  /// driver, expired or withdrawn); the ride has been removed everywhere.
  final RideRemoved? gone;

  bool get offerGone => gone != null;

  /// The answer being sent for [rideId], or null when none is.
  DriverStatus? sendingFor(String rideId) =>
      apiStatus.isLoading && ride?.id == rideId ? action : null;

  /// The ride as it stands after a successful [action]: its `driverStatus`
  /// set to the answer (already so when the server returned it).
  Ride? get updatedRide => switch ((ride, action)) {
    (final ride?, final action?) =>
      ride.dispatch.driverStatus == action
          ? ride
          : ride.withDispatch(ride.dispatch.withDriverStatus(action)),
    _ => null,
  };

  /// The ride to keep in the list after a successful [action]: accepted →
  /// [updatedRide]; rejected or cancelled → null (it leaves the list).
  Ride? get answeredRide => action == DriverStatus.accept ? updatedRide : null;

  @override
  List<Object?> get props => [
    ride,
    action,
    apiStatus,
    errorMessage,
    successMessage,
    gone,
  ];
}
