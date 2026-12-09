import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import '../../../rides/domain/entities/ride.dart';

/// One week opened: the driver's total and its rides.
@immutable
class EarningsWeekDetails extends Equatable {
  const EarningsWeekDetails({
    required this.weekString,
    this.totalDriverAmount,
    this.rides = const [],
  });

  final String weekString;
  final num? totalDriverAmount;
  final List<Ride> rides;

  @override
  List<Object?> get props => [weekString, totalDriverAmount, rides];
}
