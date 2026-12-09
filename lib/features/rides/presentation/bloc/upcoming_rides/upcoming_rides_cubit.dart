import 'package:dartz/dartz.dart';

import '../../../domain/entities/ride_page.dart';
import '../../../domain/use_cases/rides_use_case.dart';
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
}
