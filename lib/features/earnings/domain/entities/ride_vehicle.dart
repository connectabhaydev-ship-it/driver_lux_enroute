import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A ride's vehicle class (`vehicleDetails`) with its pricing at booking
/// time.
@immutable
class RideVehicle extends Equatable {
  const RideVehicle({
    required this.id,
    this.name,
    this.imageUrl,
    this.type,
    this.modes = const [],
    this.passengerCapacity,
    this.luggageCapacity,
    this.minBookingHours,
    this.basePrice,
    this.hourlyPrice,
    this.additionalHourlyPrice,
    this.hourlyBookingDetails,
    this.pickDropPerMileCharge,
    this.pickDropPerMinuteCharge,
    this.pickDropMinCharge,
    this.freeWaitingMins,
    this.waitingChargesPerMin,
    this.status,
    this.createdAt,
    this.insertedAt,
  });

  final String id;

  /// `vehicleName` (from the API, shown as-is).
  final String? name;
  final String? imageUrl;

  /// `vehicleType`; null when the server sent an unknown value.
  final VehicleType? type;

  /// Ride types the vehicle offers (`mode`).
  final List<BookingType> modes;

  final int? passengerCapacity;
  final int? luggageCapacity;
  final int? minBookingHours;

  /// Hourly and point-to-point pricing rules.
  final num? basePrice;
  final num? hourlyPrice;
  final num? additionalHourlyPrice;
  final String? hourlyBookingDetails;
  final num? pickDropPerMileCharge;
  final num? pickDropPerMinuteCharge;
  final num? pickDropMinCharge;
  final num? freeWaitingMins;
  final num? waitingChargesPerMin;

  /// `status` (e.g. `active`); the API doc lists no values.
  final String? status;

  /// `creationDate` and `insertDate`.
  final DateTime? createdAt;
  final DateTime? insertedAt;

  @override
  List<Object?> get props => [
    id,
    name,
    imageUrl,
    type,
    modes,
    passengerCapacity,
    luggageCapacity,
    minBookingHours,
    basePrice,
    hourlyPrice,
    additionalHourlyPrice,
    hourlyBookingDetails,
    pickDropPerMileCharge,
    pickDropPerMinuteCharge,
    pickDropMinCharge,
    freeWaitingMins,
    waitingChargesPerMin,
    status,
    createdAt,
    insertedAt,
  ];
}
