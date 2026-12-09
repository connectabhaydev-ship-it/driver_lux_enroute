import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/ride_vehicle.dart';

/// A booking's `vehicleDetails`, also the cache shape (same keys). Not read:
/// Mongo's `__v`.
@immutable
class RideVehicleModel extends RideVehicle {
  const RideVehicleModel({
    required super.id,
    super.name,
    super.imageUrl,
    super.type,
    super.modes,
    super.passengerCapacity,
    super.luggageCapacity,
    super.minBookingHours,
    super.basePrice,
    super.hourlyPrice,
    super.additionalHourlyPrice,
    super.hourlyBookingDetails,
    super.pickDropPerMileCharge,
    super.pickDropPerMinuteCharge,
    super.pickDropMinCharge,
    super.freeWaitingMins,
    super.waitingChargesPerMin,
    super.status,
    super.createdAt,
    super.insertedAt,
  });

  /// Null when absent or without an id.
  static RideVehicleModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    final id = json == null ? null : JsonUtils.toText(json['_id']);
    if (json == null || id == null) return null;
    final modes = JsonUtils.toStringList(json['mode']);
    return RideVehicleModel(
      id: id,
      name: JsonUtils.toText(json['vehicleName']),
      imageUrl: JsonUtils.toText(json['vehicleImage']),
      type: VehicleType.fromApi(json['vehicleType'] as String?),
      modes: [
        for (final type in BookingType.values)
          if (modes.contains(type.apiKey)) type,
      ],
      passengerCapacity: JsonUtils.toInt(json['passengerCapacity']),
      luggageCapacity: JsonUtils.toInt(json['luggageCapacity']),
      minBookingHours: JsonUtils.toInt(json['minBookingHours']),
      basePrice: JsonUtils.toNum(json['basePrice']),
      hourlyPrice: JsonUtils.toNum(json['hourlyPrice']),
      additionalHourlyPrice: JsonUtils.toNum(json['additionalHourlyPrice']),
      hourlyBookingDetails: JsonUtils.toText(json['hourlyBookingDetails']),
      pickDropPerMileCharge: JsonUtils.toNum(json['pickDropPerMileCharge']),
      pickDropPerMinuteCharge: JsonUtils.toNum(json['pickDropPerMinuteCharge']),
      pickDropMinCharge: JsonUtils.toNum(json['pickDropMinCharge']),
      freeWaitingMins: JsonUtils.toNum(json['freeWaitingMins']),
      waitingChargesPerMin: JsonUtils.toNum(json['waitingChargesPerMin']),
      status: JsonUtils.toText(json['status']),
      createdAt: JsonUtils.toDate(json['creationDate']),
      insertedAt: JsonUtils.fromEpochSeconds(json['insertDate']),
    );
  }

  factory RideVehicleModel.fromEntity(RideVehicle v) => RideVehicleModel(
    id: v.id,
    name: v.name,
    imageUrl: v.imageUrl,
    type: v.type,
    modes: v.modes,
    passengerCapacity: v.passengerCapacity,
    luggageCapacity: v.luggageCapacity,
    minBookingHours: v.minBookingHours,
    basePrice: v.basePrice,
    hourlyPrice: v.hourlyPrice,
    additionalHourlyPrice: v.additionalHourlyPrice,
    hourlyBookingDetails: v.hourlyBookingDetails,
    pickDropPerMileCharge: v.pickDropPerMileCharge,
    pickDropPerMinuteCharge: v.pickDropPerMinuteCharge,
    pickDropMinCharge: v.pickDropMinCharge,
    freeWaitingMins: v.freeWaitingMins,
    waitingChargesPerMin: v.waitingChargesPerMin,
    status: v.status,
    createdAt: v.createdAt,
    insertedAt: v.insertedAt,
  );

  Map<String, dynamic> toJson() => {
    '_id': id,
    'vehicleName': name,
    'vehicleImage': imageUrl,
    'vehicleType': type?.apiValue,
    'mode': [for (final type in modes) type.apiKey],
    'passengerCapacity': passengerCapacity,
    'luggageCapacity': luggageCapacity,
    'minBookingHours': minBookingHours,
    'basePrice': basePrice,
    'hourlyPrice': hourlyPrice,
    'additionalHourlyPrice': additionalHourlyPrice,
    'hourlyBookingDetails': hourlyBookingDetails,
    'pickDropPerMileCharge': pickDropPerMileCharge,
    'pickDropPerMinuteCharge': pickDropPerMinuteCharge,
    'pickDropMinCharge': pickDropMinCharge,
    'freeWaitingMins': freeWaitingMins,
    'waitingChargesPerMin': waitingChargesPerMin,
    'status': status,
    'creationDate': JsonUtils.toIsoOrNull(createdAt),
    'insertDate': JsonUtils.toEpochSecondsOrNull(insertedAt),
  };
}
