import '../../injection_container.dart';
import 'data/data_sources/remote/app_update_remote_data_source.dart';
import 'data/repositories/app_update_repository_impl.dart';
import 'domain/repositories/app_update_repository.dart';
import 'domain/use_cases/app_update_use_case.dart';
import 'presentation/bloc/app_update_cubit.dart';

/// Registers the app update check (shared by the customer and driver apps).
void injectAppUpdate() {
  getIt
    ..registerLazySingleton<AppUpdateRemoteDataSource>(
      () => AppUpdateRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<AppUpdateRepository>(
      () => AppUpdateRepositoryImpl(getIt()),
    )
    ..registerLazySingleton(() => AppUpdateUseCase(getIt(), getIt()))
    ..registerFactory(() => AppUpdateCubit(appUpdateUseCase: getIt()));
}
