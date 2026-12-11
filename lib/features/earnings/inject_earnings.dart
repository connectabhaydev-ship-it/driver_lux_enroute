import '../../injection_container.dart';
import 'data/data_sources/remote/earnings_remote_data_source.dart';
import 'data/repositories/earnings_repository_impl.dart';
import 'domain/repositories/earnings_repository.dart';
import 'domain/use_cases/earnings_use_case.dart';
import 'presentation/bloc/earnings_cubit.dart';
import 'presentation/bloc/stale_earnings_cubit.dart';

/// Earnings feature: Driver Payments data layer, then the cubits as
/// factories.
void injectEarnings() {
  getIt
    ..registerLazySingleton<EarningsRemoteDataSource>(
      () => EarningsRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<EarningsRepository>(
      () => EarningsRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => EarningsUseCase(getIt()))
    ..registerFactory(StaleEarningsCubit.new)
    ..registerFactory(() => EarningsCubit(earningsUseCase: getIt()));
}
