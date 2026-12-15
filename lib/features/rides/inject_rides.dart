import '../../core/services/auth_service/base_auth_service.dart';
import '../../injection_container.dart';
import 'data/data_sources/remote/rides_remote_data_source.dart';
import 'data/repositories/ride_updates_repository_impl.dart';
import 'data/repositories/rides_repository_impl.dart';
import 'domain/entities/ride.dart';
import 'domain/repositories/ride_updates_repository.dart';
import 'domain/repositories/rides_repository.dart';
import 'domain/use_cases/ride_updates_use_case.dart';
import 'domain/use_cases/rides_use_case.dart';
import 'presentation/bloc/ongoing_rides/ongoing_rides_cubit.dart';
import 'presentation/bloc/rate_rider/rate_rider_cubit.dart';
import 'presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'presentation/bloc/ride_offer/ride_offer_cubit.dart';
import 'presentation/bloc/ride_progress/ride_progress_cubit.dart';
import 'presentation/bloc/ride_route/ride_route_cubit.dart';
import 'presentation/bloc/ride_tracking/ride_tracking_cubit.dart';
import 'presentation/bloc/ride_watch/ride_watch_cubit.dart';
import 'presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';

/// Rides feature: booking list data layer, then the cubits as factories
/// (the route and tracking cubits per ride id; progress, watch and rating
/// per ride). Ride updates from pushes are created during startup (once auth is
/// ready), not lazily, so they also see the push that launched the app.
void injectRides() {
  getIt
    ..registerLazySingleton<RidesRemoteDataSource>(
      () => RidesRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<RidesRepository>(() => RidesRepositoryImpl(getIt()))
    ..registerLazySingleton(() => RidesUseCase(getIt()))
    // Waits for auth: the push service builds the router, which reads
    // BaseAuthService, so creating this earlier throws "not ready yet".
    ..registerSingletonWithDependencies<RideUpdatesRepository>(
      () => RideUpdatesRepositoryImpl(getIt(), getIt()),
      dependsOn: [BaseAuthService],
      dispose: (repo) => (repo as RideUpdatesRepositoryImpl).dispose(),
    )
    ..registerLazySingleton(() => RideUpdatesUseCase(getIt()))
    ..registerFactory(
      () => UpcomingRidesCubit(ridesUseCase: getIt(), rideUpdates: getIt()),
    )
    ..registerFactory(
      () => OngoingRidesCubit(ridesUseCase: getIt(), rideUpdates: getIt()),
    )
    ..registerFactory(() => RideOfferCubit(rideUpdates: getIt()))
    ..registerFactory(
      () => RideAssignmentCubit(ridesUseCase: getIt(), rideUpdates: getIt()),
    )
    ..registerFactoryParam<RideRouteCubit, String, void>(
      (id, _) => RideRouteCubit(rideId: id, mapsService: getIt()),
    )
    ..registerFactoryParam<RideProgressCubit, Ride, void>(
      (ride, _) => RideProgressCubit(ride: ride, ridesUseCase: getIt()),
    )
    ..registerFactoryParam<RideWatchCubit, Ride, void>(
      (ride, _) => RideWatchCubit(ride: ride, rideUpdates: getIt()),
    )
    ..registerFactoryParam<RideTrackingCubit, String, void>(
      (id, _) => RideTrackingCubit(
        rideId: id,
        locationService: getIt(),
        locationSharing: getIt(),
      ),
    )
    ..registerFactoryParam<RateRiderCubit, Ride, void>(
      (ride, _) => RateRiderCubit(ride: ride, ridesUseCase: getIt()),
    );
}
