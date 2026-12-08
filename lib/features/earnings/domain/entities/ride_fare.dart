import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'fare_breakdown_item.dart';

/// A ride's money: the estimate, the final fare, waiting, extras and the
/// tip. Durations in seconds unless named otherwise; distance in miles.
@immutable
class RideFare extends Equatable {
  const RideFare({
    this.estimatedAmount,
    this.estimatedTimeTakenSecs,
    this.estimatedMilesCovered,
    this.estimatedBreakdown = const [],
    this.payableAmount,
    this.totalPayableAmount,
    this.payableBreakdown = const [],
    this.timeTakenSecs,
    this.milesCovered,
    this.bookedHours,
    this.extendedHoursHistory = const [],
    this.meetAndGreetCharges,
    this.waitingCharges,
    this.payableSecondsWaited,
    this.freeWaitingMins,
    this.waitingTimeStartAt,
    this.waitingStartFcmSent = false,
    this.tipForDriver,
    this.isTipIncluded = false,
    this.amountDue,
  });

  final num? estimatedAmount;
  final num? estimatedTimeTakenSecs;
  final num? estimatedMilesCovered;
  final List<FareBreakdownItem> estimatedBreakdown;

  /// The fare, and the fare with extras and tip.
  final num? payableAmount;
  final num? totalPayableAmount;
  final List<FareBreakdownItem> payableBreakdown;

  final num? timeTakenSecs;
  final num? milesCovered;

  /// Hourly rides only.
  final num? bookedHours;

  /// Hour extensions (shape not documented).
  final List<Map<String, dynamic>> extendedHoursHistory;

  final num? meetAndGreetCharges;
  final num? waitingCharges;
  final num? payableSecondsWaited;
  final num? freeWaitingMins;
  final DateTime? waitingTimeStartAt;
  final bool waitingStartFcmSent;

  final num? tipForDriver;
  final bool isTipIncluded;

  /// What the rider still owes.
  final num? amountDue;

  @override
  List<Object?> get props => [
    estimatedAmount,
    estimatedTimeTakenSecs,
    estimatedMilesCovered,
    estimatedBreakdown,
    payableAmount,
    totalPayableAmount,
    payableBreakdown,
    timeTakenSecs,
    milesCovered,
    bookedHours,
    extendedHoursHistory,
    meetAndGreetCharges,
    waitingCharges,
    payableSecondsWaited,
    freeWaitingMins,
    waitingTimeStartAt,
    waitingStartFcmSent,
    tipForDriver,
    isTipIncluded,
    amountDue,
  ];
}
