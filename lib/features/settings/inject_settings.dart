import '../../injection_container.dart';
import 'data/data_sources/remote/profile_remote_data_source.dart';
import 'data/repositories/profile_repository_impl.dart';
import 'domain/repositories/profile_repository.dart';
import 'domain/use_cases/profile_use_case.dart';
import 'presentation/bloc/change_contact/change_contact_cubit.dart';
import 'presentation/bloc/change_password/change_password_cubit.dart';
import 'presentation/bloc/delete_account/delete_account_cubit.dart';
import 'presentation/bloc/driver_details/driver_details_cubit.dart';
import 'presentation/bloc/settings/settings_cubit.dart';

/// Settings feature: profile update data layer, then blocs as factories (one
/// per screen).
void injectSettings() {
  getIt
    ..registerLazySingleton<ProfileRemoteDataSource>(
      () => ProfileRemoteDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ProfileRepository>(
      () => ProfileRepositoryImpl(
        remote: getIt(),
        authRepository: getIt(),
        fileUploadService: getIt(),
      ),
    )
    ..registerLazySingleton(() => ProfileUseCase(getIt()))
    // Blocs: a new instance per screen.
    ..registerFactory(() => SettingsCubit(authUseCase: getIt()))
    ..registerFactory(
      () => DriverDetailsCubit(profileUseCase: getIt(), authUseCase: getIt()),
    )
    ..registerFactory(
      () => ChangeContactCubit(profileUseCase: getIt(), authUseCase: getIt()),
    )
    ..registerFactory(() => ChangePasswordCubit(authUseCase: getIt()))
    ..registerFactory(() => DeleteAccountCubit(authUseCase: getIt()));
}
