import '../../injection_container.dart';
import 'data/data_sources/remote/rides_remote_data_source.dart';
import 'data/repositories/rides_repository_impl.dart';
import 'domain/repositories/rides_repository.dart';
import 'domain/use_cases/rides_use_case.dart';
import 'presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'presentation/bloc/ride_route/ride_route_cubit.dart';
import 'presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';

/// Rides feature: booking list data layer, then the cubits as factories
/// (the route cubit per ride id).
void injectRides() {
  getIt
    ..registerLazySingleton<RidesRemoteDataSource>(
      () => RidesRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<RidesRepository>(() => RidesRepositoryImpl(getIt()))
    ..registerLazySingleton(() => RidesUseCase(getIt()))
    ..registerFactory(() => UpcomingRidesCubit(ridesUseCase: getIt()))
    ..registerFactory(() => RideAssignmentCubit(ridesUseCase: getIt()))
    ..registerFactoryParam<RideRouteCubit, String, void>(
      (id, _) => RideRouteCubit(rideId: id, mapsService: getIt()),
    );
}
