import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';

/// A ride's itemised fare (`fareBreakdown`): charges with the server's own
/// labels, discounts and totals.
@immutable
class FareDetails extends Equatable {
  const FareDetails({
    required this.total,
    this.currency,
    this.vehicle,
    this.trip,
    this.charges = const [],
    this.subtotal,
    this.minimumFare,
    this.minimumFareApplied = false,
    this.discounts = const [],
    this.totalDiscount = 0,
  });

  /// Lowercase ISO code (`usd`).
  final String? currency;
  final FareVehicle? vehicle;
  final FareTrip? trip;
  final List<FareCharge> charges;

  /// Sum of [charges], before [discounts].
  final num? subtotal;
  final num? minimumFare;

  /// Whether a `minimumFareAdjustment` charge lifted the fare to
  /// [minimumFare].
  final bool minimumFareApplied;

  /// The API doc gives no item example; read with the [FareCharge] shape.
  final List<FareCharge> discounts;
  final num totalDiscount;
  final num total;

  @override
  List<Object?> get props => [
    currency,
    vehicle,
    trip,
    charges,
    subtotal,
    minimumFare,
    minimumFareApplied,
    discounts,
    totalDiscount,
    total,
  ];
}

/// The vehicle a fare was priced for (`fareBreakdown.vehicle`).
@immutable
class FareVehicle extends Equatable {
  const FareVehicle({this.id, this.type, this.name});

  final String? id;

  /// Null when the server sent an unknown type.
  final VehicleType? type;
  final String? name;

  @override
  List<Object?> get props => [id, type, name];
}

/// The trip a fare was priced on (`fareBreakdown.trip`).
@immutable
class FareTrip extends Equatable {
  const FareTrip({
    this.type,
    this.distanceMiles,
    this.durationMins,
    this.isActual = false,
  });

  /// Null when the server sent an unknown type.
  final BookingType? type;
  final num? distanceMiles;
  final num? durationMins;

  /// Whether priced on the ride's actual distance and time (after it ends)
  /// rather than the estimate.
  final bool isActual;

  @override
  List<Object?> get props => [type, distanceMiles, durationMins, isActual];
}

/// One line of [FareDetails] (`charges[]` / `discounts[]`).
@immutable
class FareCharge extends Equatable {
  const FareCharge({
    required this.key,
    required this.label,
    required this.amount,
    this.note,
    this.perUnitCharge,
    this.units,
    this.unit,
    this.percentage,
    this.bookingAmount,
  });

  /// The raw API key, kept so an unknown key survives the cache; read it as
  /// [type].
  final String key;

  /// Ready-to-show text from the server ("Distance (2.52 mi x $7/mi)").
  final String label;
  final num amount;

  /// Extra server text ("Included with First Class").
  final String? note;

  /// Metered lines: price per [unit] (`mile`) and the units charged.
  final num? perUnitCharge;
  final num? units;
  final String? unit;

  /// Share-based lines (a cancellation charge): the [percentage] of the
  /// [bookingAmount] charged.
  final num? percentage;
  final num? bookingAmount;

  /// [key] as an enum; null for a key this app doesn't know yet.
  FareChargeKey? get type => FareChargeKey.fromApi(key);

  @override
  List<Object?> get props => [
    key,
    label,
    amount,
    note,
    perUnitCharge,
    units,
    unit,
    percentage,
    bookingAmount,
  ];
}
