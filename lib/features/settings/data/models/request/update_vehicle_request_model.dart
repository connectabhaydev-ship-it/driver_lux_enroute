import 'package:meta/meta.dart';

import '../../../../../core/enums/enums.dart';
import '../../../domain/entities/update_vehicle_param.dart';

/// Body for `PUT /api/driver` with vehicle fields: only the ones being
/// changed (a partial update). [documents] hold uploaded URLs.
@immutable
class UpdateVehicleRequestModel extends UpdateVehicleParams {
  UpdateVehicleRequestModel.fromEntity(UpdateVehicleParams p)
    : super(
        vehicleType: p.vehicleType,
        vehicleMakerType: p.vehicleMakerType,
        vehiclePlateNumber: p.vehiclePlateNumber,
        vehicleName: p.vehicleName,
        registrationNumber: p.registrationNumber,
        documents: p.documents,
        removedDocuments: p.removedDocuments,
        expiries: p.expiries,
        hasAirportPermit: p.hasAirportPermit,
      );

  Map<String, dynamic> toJson() => {
    'vehicleType': ?vehicleType?.apiValue,
    'vehicleMakerType': ?vehicleMakerType?.trim(),
    'vehiclePlateNumber': ?vehiclePlateNumber?.trim(),
    'vehicleName': ?vehicleName?.trim(),
    'vehicleRegistrationNumber': ?registrationNumber?.trim(),
    for (final document in removedDocuments) document.apiKey: '',
    ...documents.toApiFields,
    ...expiries.toApiFields,
    'isAirportImage': ?hasAirportPermit,
  };
}
