import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/services/location_service/geo_point.dart';

/// The signed-in driver (`data` of the driver login / profile responses).
@immutable
class DriverEntity extends Equatable {
  const DriverEntity({
    required this.id,
    required this.fullName,
    required this.email,
    this.mobile,
    this.status,
    this.documents = const {},
    this.clearedDocuments = const {},
    this.vehicle = const DriverVehicleEntity(),
    this.currentLocation,
    this.version,
    this.createdAt,
    this.insertedAt,
    this.rating = const DriverRatingEntity(),
    this.isOnline = false,
    this.lastSeen,
    this.currentLocationUpdatedAt,
    this.receiveFcms = true,
    this.deletion = const DriverDeletionEntity(),
  });

  /// `driverId` (falls back to `_id`).
  final String id;
  final String fullName;
  final String email;

  /// With country code.
  final String? mobile;

  /// Account status (`active` once an admin approves). Raw: the API doc
  /// lists no other values.
  final String? status;

  /// Uploaded image URLs (profile photo, vehicle photo, documents, airport
  /// permit); missing = none.
  final Map<DriverDocument, String> documents;

  /// Documents the response sent as an empty string (removed by the
  /// driver). Only used by [mergedWith] to drop the stored URL; never cached.
  final Set<DriverDocument> clearedDocuments;
  final DriverVehicleEntity vehicle;
  final GeoPoint? currentLocation;

  /// App version sent at sign-up / login.
  final String? version;
  final DateTime? createdAt;
  final DateTime? insertedAt;
  final DriverRatingEntity rating;
  final bool isOnline;

  /// `lastSeen` (epoch seconds); null when never seen.
  final DateTime? lastSeen;

  /// When [currentLocation] was last sent; null when never.
  final DateTime? currentLocationUpdatedAt;

  /// Whether the driver receives push notifications.
  final bool receiveFcms;
  final DriverDeletionEntity deletion;

  /// Photo URL; null when the driver has none.
  String? get profilePic => documents[DriverDocument.profilePic];

  /// [newer] (a profile / update response) over this driver: an empty or
  /// missing value in [newer] keeps the current one, and document URLs are
  /// merged (a document [newer] sent as empty is removed). Login and update responses merge this way, so the session keeps
  /// one driver record.
  DriverEntity mergedWith(DriverEntity newer) {
    String pick(String current, String next) =>
        next.trim().isEmpty ? current : next;
    String? pickOptional(String? current, String? next) =>
        next == null || next.trim().isEmpty ? current : next;
    return DriverEntity(
      id: pick(id, newer.id),
      fullName: pick(fullName, newer.fullName),
      email: pick(email, newer.email),
      mobile: pickOptional(mobile, newer.mobile),
      status: pickOptional(status, newer.status),
      documents: {
        for (final entry in documents.entries)
          if (!newer.clearedDocuments.contains(entry.key))
            entry.key: entry.value,
        ...newer.documents,
      },
      vehicle: newer.vehicle == const DriverVehicleEntity()
          ? vehicle
          : newer.vehicle,
      currentLocation: newer.currentLocation ?? currentLocation,
      version: pickOptional(version, newer.version),
      createdAt: newer.createdAt ?? createdAt,
      insertedAt: newer.insertedAt ?? insertedAt,
      rating: newer.rating == const DriverRatingEntity()
          ? rating
          : newer.rating,
      isOnline: newer.isOnline,
      lastSeen: newer.lastSeen ?? lastSeen,
      currentLocationUpdatedAt:
          newer.currentLocationUpdatedAt ?? currentLocationUpdatedAt,
      receiveFcms: newer.receiveFcms,
      deletion: newer.deletion == const DriverDeletionEntity()
          ? deletion
          : newer.deletion,
    );
  }

  @override
  List<Object?> get props => [
    id,
    fullName,
    email,
    mobile,
    status,
    documents,
    clearedDocuments,
    vehicle,
    currentLocation,
    version,
    createdAt,
    insertedAt,
    rating,
    isOnline,
    lastSeen,
    currentLocationUpdatedAt,
    receiveFcms,
    deletion,
  ];
}

/// The driver's rating: [count] ratings averaging [value].
@immutable
class DriverRatingEntity extends Equatable {
  const DriverRatingEntity({this.count = 0, this.value = 0});

  /// `rateCount`.
  final int count;

  /// `rateValue`.
  final double value;

  @override
  List<Object?> get props => [count, value];
}

/// Account deletion details; all null while the account is live.
@immutable
class DriverDeletionEntity extends Equatable {
  const DriverDeletionEntity({
    this.mobile,
    this.email,
    this.deletedAt,
    this.deletedBy,
  });

  /// `deletedMobile` / `deletedEmail`: the contact details freed on delete.
  final String? mobile;
  final String? email;
  final DateTime? deletedAt;
  final String? deletedBy;

  bool get isDeleted => deletedAt != null;

  @override
  List<Object?> get props => [mobile, email, deletedAt, deletedBy];
}

/// The driver's vehicle and permit details (their images are
/// [DriverEntity.documents]). Expiry dates stay as the API's
/// `MM-DD-YYYY` strings until a screen shows them.
@immutable
class DriverVehicleEntity extends Equatable {
  const DriverVehicleEntity({
    this.type,
    this.name,
    this.makerType,
    this.plateNumber,
    this.registrationNumber,
    this.registrationExpiry,
    this.insuranceExpiry,
    this.drivingLicenseExpiry,
    this.hasAirportPermit = false,
  });

  final VehicleType? type;
  final String? name;
  final String? makerType;
  final String? plateNumber;
  final String? registrationNumber;
  final String? registrationExpiry;
  final String? insuranceExpiry;
  final String? drivingLicenseExpiry;

  /// `isAirportImage`; the permit image is [DriverDocument.airportImage].
  final bool hasAirportPermit;

  @override
  List<Object?> get props => [
    type,
    name,
    makerType,
    plateNumber,
    registrationNumber,
    registrationExpiry,
    insuranceExpiry,
    drivingLicenseExpiry,
    hasAirportPermit,
  ];
}
