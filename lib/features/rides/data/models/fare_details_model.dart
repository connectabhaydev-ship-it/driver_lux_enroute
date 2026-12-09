import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/fare_details.dart';

/// `fareBreakdown` of a ride (also the cache shape).
@immutable
class FareDetailsModel extends FareDetails {
  const FareDetailsModel({
    required super.total,
    super.currency,
    super.vehicle,
    super.trip,
    super.charges,
    super.subtotal,
    super.minimumFare,
    super.minimumFareApplied,
    super.discounts,
    super.totalDiscount,
  });

  /// Null when missing or without a `total`.
  static FareDetailsModel? fromJson(Object? value) {
    final json = JsonUtils.toMap(value);
    final total = JsonUtils.toNum(json?['total']);
    if (json == null || total == null) return null;
    final vehicle = JsonUtils.toMap(json['vehicle']);
    final trip = JsonUtils.toMap(json['trip']);
    return FareDetailsModel(
      total: total,
      currency: JsonUtils.toText(json['currency']),
      vehicle: vehicle == null
          ? null
          : FareVehicle(
              id: JsonUtils.toText(vehicle['vehicleId']),
              type: VehicleType.fromApi(vehicle['vehicleType'] as String?),
              name: JsonUtils.toText(vehicle['vehicleName']),
            ),
      trip: trip == null
          ? null
          : FareTrip(
              type: BookingType.fromApi(trip['type'] as String?),
              distanceMiles: JsonUtils.toNum(trip['distanceMiles']),
              durationMins: JsonUtils.toNum(trip['durationMins']),
              isActual: JsonUtils.toBool(trip['isActual']),
            ),
      charges: _charges(json['charges']),
      subtotal: JsonUtils.toNum(json['subtotal']),
      minimumFare: JsonUtils.toNum(json['minimumFare']),
      minimumFareApplied: JsonUtils.toBool(json['minimumFareApplied']),
      discounts: _charges(json['discounts']),
      totalDiscount: JsonUtils.toNum(json['totalDiscount']) ?? 0,
    );
  }

  factory FareDetailsModel.fromEntity(FareDetails e) => FareDetailsModel(
    total: e.total,
    currency: e.currency,
    vehicle: e.vehicle,
    trip: e.trip,
    charges: e.charges,
    subtotal: e.subtotal,
    minimumFare: e.minimumFare,
    minimumFareApplied: e.minimumFareApplied,
    discounts: e.discounts,
    totalDiscount: e.totalDiscount,
  );

  /// Same keys as [fromJson] (HydratedBloc cache).
  Map<String, dynamic> toJson() => {
    'currency': currency,
    if (vehicle case final v?)
      'vehicle': {
        'vehicleId': v.id,
        'vehicleType': v.type?.name,
        'vehicleName': v.name,
      },
    if (trip case final t?)
      'trip': {
        'type': t.type?.apiKey,
        'distanceMiles': t.distanceMiles,
        'durationMins': t.durationMins,
        'isActual': t.isActual,
      },
    'charges': [for (final c in charges) _chargeJson(c)],
    'subtotal': subtotal,
    'minimumFare': minimumFare,
    'minimumFareApplied': minimumFareApplied,
    'discounts': [for (final c in discounts) _chargeJson(c)],
    'totalDiscount': totalDiscount,
    'total': total,
  };

  static Map<String, dynamic> _chargeJson(FareCharge c) => {
    'key': c.key,
    'label': c.label,
    'amount': c.amount,
    'note': c.note,
    'perUnitCharge': c.perUnitCharge,
    'units': c.units,
    'unit': c.unit,
    'percentage': c.percentage,
    'bookingAmount': c.bookingAmount,
  };

  /// Lines without a `key` or `label` are skipped (nothing to show).
  static List<FareCharge> _charges(Object? json) => [
    for (final item in JsonUtils.toMapList(json))
      if (JsonUtils.toText(item['key']) case final key?)
        if (JsonUtils.toText(item['label']) case final label?)
          FareCharge(
            key: key,
            label: label,
            amount: JsonUtils.toNum(item['amount']) ?? 0,
            note: JsonUtils.toText(item['note']),
            perUnitCharge: JsonUtils.toNum(item['perUnitCharge']),
            units: JsonUtils.toNum(item['units']),
            unit: JsonUtils.toText(item['unit']),
            percentage: JsonUtils.toNum(item['percentage']),
            bookingAmount: JsonUtils.toNum(item['bookingAmount']),
          ),
  ];
}
