import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'ride.dart';

/// One page of the booking list: its [rides] and the [totalCount] across all
/// pages (`data.totalCount`).
@immutable
class RidePage extends Equatable {
  const RidePage({this.rides = const [], this.totalCount = 0});

  final List<Ride> rides;
  final int totalCount;

  @override
  List<Object?> get props => [rides, totalCount];
}
