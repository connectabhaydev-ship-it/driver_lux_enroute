import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_entity.dart';

/// The driver profile. Fields follow the API doc's register / profile
/// fields; no response example yet (docs/plans/auth_plan.md, decision 5).
@immutable
class DriverModel extends DriverEntity {
  const DriverModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.mobile,
    super.status,
    super.documents,
    super.vehicle,
    super.currentLocation,
    super.version,
    super.createdAt,
    super.insertedAt,
  });

  factory DriverModel.fromJson(Map<String, dynamic> json) => DriverModel(
    id:
        JsonUtils.toText(json['driverId']) ??
        JsonUtils.toText(json['_id']) ??
        '',
    fullName: JsonUtils.toText(json['fullName']) ?? '',
    email: JsonUtils.toText(json['email']) ?? '',
    mobile: JsonUtils.toText(json['mobile']),
    status: JsonUtils.toText(json['status']),
    documents: {
      for (final document in DriverDocument.values)
        document: ?JsonUtils.toText(json[document.apiKey]),
    },
    vehicle: DriverVehicleEntity(
      type: VehicleType.fromApi(JsonUtils.toText(json['vehicleType'])),
      name: JsonUtils.toText(json['vehicleName']),
      imageUrl: JsonUtils.toText(json['vehicleImage']),
      makerType: JsonUtils.toText(json['vehicleMakerType']),
      plateNumber: JsonUtils.toText(json['vehiclePlateNumber']),
      registrationNumber: JsonUtils.toText(json['vehicleRegistrationNumber']),
      registrationExpiry: JsonUtils.toText(json['vehicleRegistrationExpiry']),
      insuranceExpiry: JsonUtils.toText(json['insuranceExpiry']),
      drivingLicenseExpiry: JsonUtils.toText(json['drivingLicenseExpiry']),
      hasAirportPermit: JsonUtils.toBool(json['isAirportImage']),
      airportPermitUrl: JsonUtils.toText(json['airportImage']),
    ),
    currentLocation: GeoPoint.fromLatLng(json['currentLocation']),
    version: JsonUtils.toText(json['version']),
    createdAt: JsonUtils.toDate(json['creationDate']),
    insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
  );

  factory DriverModel.fromEntity(DriverEntity e) => DriverModel(
    id: e.id,
    fullName: e.fullName,
    email: e.email,
    mobile: e.mobile,
    status: e.status,
    documents: e.documents,
    vehicle: e.vehicle,
    currentLocation: e.currentLocation,
    version: e.version,
    createdAt: e.createdAt,
    insertedAt: e.insertedAt,
  );

  /// Same shape as the API, so [DriverModel.fromJson] reads it back.
  Map<String, dynamic> toJson() {
    final v = vehicle;
    final created = createdAt;
    final inserted = insertedAt;
    final location = currentLocation;
    return {
      'driverId': id,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'status': status,
      for (final entry in documents.entries) entry.key.apiKey: entry.value,
      'vehicleType': v.type?.apiValue,
      'vehicleName': v.name,
      'vehicleImage': v.imageUrl,
      'vehicleMakerType': v.makerType,
      'vehiclePlateNumber': v.plateNumber,
      'vehicleRegistrationNumber': v.registrationNumber,
      'vehicleRegistrationExpiry': v.registrationExpiry,
      'insuranceExpiry': v.insuranceExpiry,
      'drivingLicenseExpiry': v.drivingLicenseExpiry,
      'isAirportImage': v.hasAirportPermit,
      'airportImage': v.airportPermitUrl,
      // The API's `{lat, lng}` (what [GeoPoint.fromLatLng] reads).
      'currentLocation': location == null
          ? null
          : {'lat': location.latitude, 'lng': location.longitude},
      'version': version,
      'creationDate': created?.toUtc().toIso8601String(),
      'insertDate': inserted == null
          ? null
          : JsonUtils.toEpochSeconds(inserted),
    };
  }
}
