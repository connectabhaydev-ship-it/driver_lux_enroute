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

/// A local image chosen for [document] (replaces any earlier one).
@immutable
final class DocumentPicked extends VehicleDetailsEvent {
  const DocumentPicked({required this.document, required this.path});

  final DriverDocument document;
  final String path;

  @override
  List<Object?> get props => [document, path];
}

@immutable
final class VehicleDetailsSubmitted extends VehicleDetailsEvent {
  const VehicleDetailsSubmitted({
    required this.account,
    required this.vehicleMakerType,
    required this.vehiclePlateNumber,
  });

  /// The sign-up form with its verified `otpToken`.
  final SignUpParams account;
  final String vehicleMakerType;
  final String vehiclePlateNumber;

  @override
  List<Object?> get props => [
    account.email,
    vehicleMakerType,
    vehiclePlateNumber,
  ];
}
