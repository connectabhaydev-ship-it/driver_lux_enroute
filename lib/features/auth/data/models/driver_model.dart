import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/driver_entity.dart';

/// The driver profile (`data` of the login / profile responses). Reads
/// every response field except the duplicate `_id` (fallback for
/// `driverId`) and `__v`.
@immutable
class DriverModel extends DriverEntity {
  const DriverModel({
    required super.id,
    required super.fullName,
    required super.email,
    super.mobile,
    super.status,
    super.documents,
    super.clearedDocuments,
    super.vehicle,
    super.currentLocation,
    super.version,
    super.createdAt,
    super.insertedAt,
    super.rating,
    super.isOnline,
    super.lastSeen,
    super.currentLocationUpdatedAt,
    super.receiveFcms,
    super.deletion,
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
    clearedDocuments: {
      for (final document in DriverDocument.values)
        if (json[document.apiKey] case final String value
            when value.trim().isEmpty)
          document,
    },
    vehicle: DriverVehicleEntity(
      type: VehicleType.fromApi(JsonUtils.toText(json['vehicleType'])),
      name: JsonUtils.toText(json['vehicleName']),
      makerType: JsonUtils.toText(json['vehicleMakerType']),
      plateNumber: JsonUtils.toText(json['vehiclePlateNumber']),
      registrationNumber: JsonUtils.toText(json['vehicleRegistrationNumber']),
      registrationExpiry: JsonUtils.toText(json['vehicleRegistrationExpiry']),
      insuranceExpiry: JsonUtils.toText(json['insuranceExpiry']),
      drivingLicenseExpiry: JsonUtils.toText(json['drivingLicenseExpiry']),
      hasAirportPermit: JsonUtils.toBool(json['isAirportImage']),
    ),
    currentLocation: GeoPoint.fromLatLng(json['currentLocation']),
    version: JsonUtils.toText(json['version']),
    createdAt: JsonUtils.toDate(json['creationDate']),
    insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
    rating: DriverRatingEntity(
      count: JsonUtils.toInt(json['rateCount']) ?? 0,
      value: JsonUtils.toNum(json['rateValue'])?.toDouble() ?? 0,
    ),
    isOnline: JsonUtils.toBool(json['isOnline']),
    lastSeen: JsonUtils.fromEpochSeconds(json['lastSeen']),
    currentLocationUpdatedAt: JsonUtils.fromEpochSeconds(
      json['currentLocationUpdatedAt'],
    ),
    // Missing (older cache) → on, the API's default.
    receiveFcms:
        json['receiveFcms'] == null || JsonUtils.toBool(json['receiveFcms']),
    deletion: DriverDeletionEntity(
      mobile: JsonUtils.toText(json['deletedMobile']),
      email: JsonUtils.toText(json['deletedEmail']),
      deletedAt: JsonUtils.fromEpochSeconds(json['deletedAt']),
      deletedBy: JsonUtils.toText(json['deletedBy']),
    ),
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
    rating: e.rating,
    isOnline: e.isOnline,
    lastSeen: e.lastSeen,
    currentLocationUpdatedAt: e.currentLocationUpdatedAt,
    receiveFcms: e.receiveFcms,
    deletion: e.deletion,
  );

  /// Same shape as the API, so [DriverModel.fromJson] reads it back.
  Map<String, dynamic> toJson() {
    final v = vehicle;
    final created = createdAt;
    final inserted = insertedAt;
    final location = currentLocation;
    final seen = lastSeen;
    final locatedAt = currentLocationUpdatedAt;
    final deletedAt = deletion.deletedAt;
    return {
      'driverId': id,
      'fullName': fullName,
      'email': email,
      'mobile': mobile,
      'status': status,
      for (final entry in documents.entries) entry.key.apiKey: entry.value,
      'vehicleType': v.type?.apiValue,
      'vehicleName': v.name,
      'vehicleMakerType': v.makerType,
      'vehiclePlateNumber': v.plateNumber,
      'vehicleRegistrationNumber': v.registrationNumber,
      'vehicleRegistrationExpiry': v.registrationExpiry,
      'insuranceExpiry': v.insuranceExpiry,
      'drivingLicenseExpiry': v.drivingLicenseExpiry,
      'isAirportImage': v.hasAirportPermit,
      'currentLocation': location?.toLatLng(),
      'version': version,
      'creationDate': created?.toUtc().toIso8601String(),
      'insertDate': inserted == null
          ? null
          : JsonUtils.toEpochSeconds(inserted),
      'rateCount': rating.count,
      'rateValue': rating.value,
      'isOnline': isOnline,
      'lastSeen': seen == null ? null : JsonUtils.toEpochSeconds(seen),
      'currentLocationUpdatedAt': locatedAt == null
          ? null
          : JsonUtils.toEpochSeconds(locatedAt),
      'receiveFcms': receiveFcms,
      'deletedMobile': deletion.mobile,
      'deletedEmail': deletion.email,
      'deletedAt': deletedAt == null
          ? null
          : JsonUtils.toEpochSeconds(deletedAt),
      'deletedBy': deletion.deletedBy,
    };
  }
}
