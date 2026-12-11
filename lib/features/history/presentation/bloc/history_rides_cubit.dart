import 'package:dartz/dartz.dart';

import '../../../../core/enums/enums.dart';
import '../../../rides/domain/entities/ride_page.dart';
import '../../../rides/domain/use_cases/rides_use_case.dart';
import '../../../rides/presentation/bloc/ride_list/ride_list_cubit.dart';

/// One History tab's rides ([tab]: completed or cancelled; Upcoming has its
/// own `UpcomingRidesCubit`), paged
/// and cached by [RideListCubit]. Each tab caches under its own [id].
class HistoryRidesCubit extends RideListCubit {
  HistoryRidesCubit({required this.tab, required RidesUseCase ridesUseCase})
    : _rides = ridesUseCase;

  final TripHistoryTab tab;
  final RidesUseCase _rides;

  @override
  String get id => tab.name;

  @override
  Future<Either<Exception, RidePage>> fetchPage({int offset = 0}) =>
      _rides.getHistory(tab, offset: offset);
}
