import 'dart:async';

import 'package:dartz/dartz.dart';

import '../../../domain/entities/ride_page.dart';
import '../../../domain/entities/ride_update.dart';
import '../../../domain/use_cases/ride_updates_use_case.dart';
import '../../../domain/use_cases/rides_use_case.dart';
import '../ride_list/ride_list_cubit.dart';

/// Upcoming Rides tab: `time=future` (scheduled and active rides plus open
/// dispatch offers), paged and cached by [RideListCubit]. Pushes keep it in
/// step ([RideUpdatesUseCase]): new offers, cancels, reassigns and changes.
class UpcomingRidesCubit extends RideListCubit {
  UpcomingRidesCubit({
    required RidesUseCase ridesUseCase,
    required RideUpdatesUseCase rideUpdates,
  }) : _rides = ridesUseCase,
       _updates = rideUpdates {
    _updatesSub = _updates.updates.listen(applyUpdate);
  }

  final RidesUseCase _rides;
  final RideUpdatesUseCase _updates;
  late final StreamSubscription<RideUpdate> _updatesSub;

  @override
  Future<Either<Exception, RidePage>> fetchPage({int offset = 0}) =>
      _rides.getUpcoming(offset: offset);

  /// First open: the cached list, reloaded silently when a ride push came
  /// while the list wasn't open (e.g. the push that launched the app).
  @override
  Future<void> load() async {
    if (_updates.takeMissed() && state.rides != null) return refresh();
    return super.load();
  }

  @override
  Future<void> close() async {
    await _updatesSub.cancel();
    return super.close();
  }
}
