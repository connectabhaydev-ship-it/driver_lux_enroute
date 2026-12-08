import '../../core/services/services.dart';
import '../../injection_container.dart';
import 'data/data_sources/local/auth_local_data_source.dart';
import 'data/data_sources/remote/auth_remote_data_source.dart';
import 'data/repositories/auth_repository_impl.dart';
import 'data/services/auth_service.dart';
import 'domain/repositories/auth_repository.dart';
import 'domain/use_cases/auth_use_case.dart';
import 'presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'presentation/bloc/login/login_bloc.dart';
import 'presentation/bloc/logout/logout_cubit.dart';
import 'presentation/bloc/reset_password/reset_password_bloc.dart';
import 'presentation/bloc/sign_up/sign_up_bloc.dart';
import 'presentation/bloc/vehicle_details/vehicle_details_bloc.dart';
import 'presentation/bloc/verify_otp/verify_otp_bloc.dart';

/// Registers the auth feature. `AuthService` is also registered as
/// [BaseAuthService], which turns on auth tokens and 401 handling.
void injectAuth() {
  getIt
    ..registerLazySingleton<AuthLocalDataSource>(
      () => AuthLocalDataSourceImpl(getIt()),
    )
    ..registerSingletonAsync<AuthService>(() async {
      final service = AuthService(getIt(), getIt(), getIt());
      await service.init();
      return service;
    }, dependsOn: [BaseStorageService])
    ..registerSingletonWithDependencies<BaseAuthService>(
      getIt.get<AuthService>,
      dependsOn: [AuthService],
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(getIt(), getIt(), getIt(), getIt()),
    )
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(
        remote: getIt(),
        authService: getIt(),
        fileUpload: getIt(),
      ),
    )
    ..registerLazySingleton(() => AuthUseCase(getIt()))
    // Blocs: a new instance per screen.
    ..registerFactory(() => LoginBloc(authUseCase: getIt()))
    ..registerFactory(() => SignUpBloc(authUseCase: getIt()))
    ..registerFactory(() => VerifyOtpBloc(authUseCase: getIt()))
    ..registerFactory(() => ForgotPasswordBloc(authUseCase: getIt()))
    ..registerFactory(() => ResetPasswordBloc(authUseCase: getIt()))
    ..registerFactory(
      () => VehicleDetailsBloc(authUseCase: getIt(), profileUseCase: getIt()),
    )
    ..registerFactory(() => LogoutCubit(authUseCase: getIt()));
}
