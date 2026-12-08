import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A partial vehicle update (`PUT /api/driver`, Settings → Vehicle Details):
/// a null field and an absent map entry are left unchanged.
@immutable
class UpdateVehicleParams {
  const UpdateVehicleParams({
    this.vehicleType,
    this.vehicleMakerType,
    this.vehiclePlateNumber,
    this.vehicleName,
    this.registrationNumber,
    this.documents = const {},
    this.removedDocuments = const {},
    this.expiries = const {},
    this.hasAirportPermit,
  });

  final VehicleType? vehicleType;
  final String? vehicleMakerType;
  final String? vehiclePlateNumber;

  /// `vehicleName`: the model ("Mercedes E-Class").
  final String? vehicleName;

  /// `vehicleRegistrationNumber`.
  final String? registrationNumber;

  /// Newly picked images: local file paths from the screen; the repository
  /// uploads them and sends the resulting URLs ([withDocuments]).
  final Map<DriverDocument, String> documents;

  /// Stored images the driver removed (sent as `""`).
  final Set<DriverDocument> removedDocuments;

  /// Changed expiry dates per document with a [DriverDocument.expiryApiKey].
  final Map<DriverDocument, DateTime> expiries;

  /// `isAirportImage`.
  final bool? hasAirportPermit;

  /// Nothing to send.
  bool get isEmpty =>
      vehicleType == null &&
      vehicleMakerType == null &&
      vehiclePlateNumber == null &&
      vehicleName == null &&
      registrationNumber == null &&
      documents.isEmpty &&
      removedDocuments.isEmpty &&
      expiries.isEmpty &&
      hasAirportPermit == null;

  UpdateVehicleParams withDocuments(Map<DriverDocument, String> documents) =>
      UpdateVehicleParams(
        vehicleType: vehicleType,
        vehicleMakerType: vehicleMakerType,
        vehiclePlateNumber: vehiclePlateNumber,
        vehicleName: vehicleName,
        registrationNumber: registrationNumber,
        documents: documents,
        removedDocuments: removedDocuments,
        expiries: expiries,
        hasAirportPermit: hasAirportPermit,
      );
}
