import 'package:dartz/dartz.dart';

import '../../../../../core/network/network.dart';
import '../../../domain/entities/ride_page.dart';
import '../../../domain/use_cases/rides_use_case.dart';
import '../ride_assignment/ride_assignment_cubit.dart';
import '../ride_list/ride_list_cubit.dart';

/// Upcoming Rides tab: `time=future` (scheduled and active rides plus open
/// dispatch offers), paged and cached by [RideListCubit].
class UpcomingRidesCubit extends RideListCubit {
  UpcomingRidesCubit({required RidesUseCase ridesUseCase})
    : _rides = ridesUseCase;

  final RidesUseCase _rides;

  @override
  Future<Either<Exception, RidePage>> fetchPage({int offset = 0}) =>
      _rides.getUpcoming(offset: offset);

  /// Shows the driver's answer without a refetch: an accepted offer stays as
  /// an upcoming ride; a rejected offer or a cancelled ride leaves the list.
  void applyAnswer(RideAssignmentState answer) {
    final ride = answer.ride;
    if (ride == null || !answer.apiStatus.isSuccess) return;
    switch (answer.answeredRide) {
      case final accepted?:
        replace(accepted);
      case null:
        remove(ride.id);
    }
  }
}
