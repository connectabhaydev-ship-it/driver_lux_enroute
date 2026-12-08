part of 'vehicle_details_bloc.dart';

@immutable
sealed class VehicleDetailsEvent extends Equatable {
  const VehicleDetailsEvent();
}

@immutable
final class VehicleTypeSelected extends VehicleDetailsEvent {
  const VehicleTypeSelected(this.type);

  final VehicleType type;

  @override
  List<Object?> get props => [type];
}

/// The signed-in [driver]'s stored vehicle details, shown for editing.
@immutable
final class VehicleDetailsPrefilled extends VehicleDetailsEvent {
  const VehicleDetailsPrefilled(this.driver);

  final DriverEntity driver;

  @override
  List<Object?> get props => [driver];
}

/// A local image chosen for [document] (replaces any earlier one).
@immutable
final class DocumentPicked extends VehicleDetailsEvent {
  const DocumentPicked({required this.document, required this.path});

  final DriverDocument document;
  final String path;

  @override
  List<Object?> get props => [document, path];
}

/// The image of [document] removed (picked file and stored URL).
@immutable
final class DocumentRemoved extends VehicleDetailsEvent {
  const DocumentRemoved(this.document);

  final DriverDocument document;

  @override
  List<Object?> get props => [document];
}

/// The expiry [date] of [document] (one with a `expiryApiKey`).
@immutable
final class ExpiryPicked extends VehicleDetailsEvent {
  const ExpiryPicked({required this.document, required this.date});

  final DriverDocument document;
  final DateTime date;

  @override
  List<Object?> get props => [document, date];
}

/// "I have an airport permit" ticked or cleared (`isAirportImage`).
@immutable
final class AirportPermitToggled extends VehicleDetailsEvent {
  const AirportPermitToggled(this.value);

  final bool value;

  @override
  List<Object?> get props => [value];
}

@immutable
final class VehicleDetailsSubmitted extends VehicleDetailsEvent {
  const VehicleDetailsSubmitted({
    required this.account,
    required this.vehicleMakerType,
    required this.vehiclePlateNumber,
    this.vehicleName = '',
    this.registrationNumber = '',
  });

  /// The sign-up form with its verified `otpToken`.
  final SignUpParams account;
  final String vehicleMakerType;
  final String vehiclePlateNumber;
  final String vehicleName;
  final String registrationNumber;

  @override
  List<Object?> get props => [
    account.email,
    vehicleMakerType,
    vehiclePlateNumber,
    vehicleName,
    registrationNumber,
  ];
}

/// Settings → Vehicle Details: save the [params] built by
/// `VehicleDetailsBloc.changes` (sent only when not empty).
@immutable
final class VehicleDetailsUpdated extends VehicleDetailsEvent {
  const VehicleDetailsUpdated(this.params);

  final UpdateVehicleParams params;

  @override
  List<Object?> get props => [params];
}
