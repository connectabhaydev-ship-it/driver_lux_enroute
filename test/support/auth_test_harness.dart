import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/driver_entity.dart';
import 'package:driver_lux_enroute/features/auth/domain/repositories/auth_repository.dart';
import 'package:driver_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/forgot_password/forgot_password_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/logout/logout_cubit.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/reset_password/reset_password_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/sign_up/sign_up_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/vehicle_details/vehicle_details_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/verify_otp/verify_otp_bloc.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/delete_account/delete_account_cubit.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/settings/settings_cubit.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_env_values.dart';
import 'in_memory_hydrated_storage.dart';

/// Records every repository call by name; any call not overridden throws
/// (unexpected call).
class RecordingAuthRepository implements AuthRepository {
  final List<String> calls = [];

  @override
  DriverEntity? currentDriver = const DriverEntity(
    id: '1',
    fullName: 'Test Driver',
    email: 'test@example.com',
  );

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName.toString());
    return super.noSuchMethod(invocation);
  }
}

class SilentAlertService implements BaseAlertService {
  final List<String> messages = [];
  @override
  void showAlert(String message, {String? title}) => messages.add(message);
  @override
  void showErrorMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => messages.add(message);
  @override
  void showSuccessMessage(
    String message, {
    Duration? duration,
    DismissDirection? dismissDirection,
  }) => messages.add(message);
}

/// Registers what auth and settings screens resolve from GetIt, backed by
/// [repository] (default: a fresh [RecordingAuthRepository]).
Future<RecordingAuthRepository> setUpAuthScreens([
  RecordingAuthRepository? repository,
]) async {
  await getIt.reset();
  EnvironmentConfig.initialize(
    environment: AppEnvironment.development,
    values: const FakeEnvValues(),
  );
  HydratedBloc.storage = InMemoryHydratedStorage();
  final repo = repository ?? RecordingAuthRepository();
  final useCase = AuthUseCase(repo);
  getIt
    ..registerSingleton<BaseAlertService>(SilentAlertService())
    ..registerFactory(() => LoginBloc(authUseCase: useCase))
    ..registerFactory(() => SignUpBloc(authUseCase: useCase))
    ..registerFactory(() => VerifyOtpBloc(authUseCase: useCase))
    ..registerFactory(() => ForgotPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => ResetPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => VehicleDetailsBloc(authUseCase: useCase))
    ..registerFactory(() => LogoutCubit(authUseCase: useCase))
    ..registerFactory(() => SettingsCubit(authUseCase: useCase))
    ..registerFactory(() => DeleteAccountCubit(authUseCase: useCase));
  return repo;
}

Widget authApp(Widget home) => MaterialApp(
  theme: AppLightTheme.theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
