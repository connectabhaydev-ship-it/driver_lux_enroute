import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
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
import 'package:driver_lux_enroute/features/chat/domain/entities/peer_unread_count.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/peer_unread/peer_unread_cubit.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/unread_chats/unread_chats_cubit.dart';
import 'package:driver_lux_enroute/features/earnings/domain/use_cases/earnings_use_case.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/earnings_cubit.dart';
import 'package:driver_lux_enroute/features/earnings/presentation/bloc/stale_earnings_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/history_rides_cubit.dart';
import 'package:driver_lux_enroute/features/history/presentation/bloc/stale_history_cubit.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ongoing_rides/ongoing_rides_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_assignment/ride_assignment_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/ride_offer/ride_offer_cubit.dart';
import 'package:driver_lux_enroute/features/rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import 'package:driver_lux_enroute/features/settings/domain/entities/profile_update_result.dart';
import 'package:driver_lux_enroute/features/settings/domain/entities/update_profile_param.dart';
import 'package:driver_lux_enroute/features/settings/domain/entities/update_vehicle_param.dart';
import 'package:driver_lux_enroute/features/settings/domain/repositories/profile_repository.dart';
import 'package:driver_lux_enroute/features/settings/domain/use_cases/profile_use_case.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/change_contact/change_contact_cubit.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/change_password/change_password_cubit.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/delete_account/delete_account_cubit.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/driver_details/driver_details_cubit.dart';
import 'package:driver_lux_enroute/features/settings/presentation/bloc/settings/settings_cubit.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_chat_repository.dart';
import 'fake_driver_permission_service.dart';
import 'fake_earnings_repository.dart';
import 'fake_env_values.dart';
import 'fake_ride_updates_repository.dart';
import 'fake_rides_repository.dart';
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
  Future<DriverEntity?> updateCurrentDriver(DriverEntity driver) async {
    calls.add('updateCurrentDriver');
    return currentDriver = currentDriver?.mergedWith(driver);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName.toString());
    return super.noSuchMethod(invocation);
  }
}

/// Saves into the [RecordingAuthRepository] session, with no network.
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._auth);

  final RecordingAuthRepository _auth;

  final List<UpdateProfileParams> updates = [];

  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  ) async {
    updates.add(params);
    final driver = await _auth.updateCurrentDriver(
      DriverEntity(
        id: '',
        fullName: params.fullName ?? '',
        email: params.email ?? '',
        mobile: params.mobile,
      ),
    );
    return Right(ProfileUpdateResult(driver: driver!, message: ''));
  }

  final List<String> photoPaths = [];

  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  ) async {
    photoPaths.add(filePath);
    final driver = await _auth.updateCurrentDriver(
      DriverEntity(
        id: '',
        fullName: '',
        email: '',
        documents: {DriverDocument.profilePic: 'https://x.co/$filePath'},
      ),
    );
    return Right(ProfileUpdateResult(driver: driver!, message: ''));
  }

  final List<UpdateVehicleParams> vehicleUpdates = [];

  @override
  Future<Either<Exception, ProfileUpdateResult>> updateVehicle(
    UpdateVehicleParams params,
  ) async {
    vehicleUpdates.add(params);
    final driver = await _auth.updateCurrentDriver(
      DriverEntity(
        id: '',
        fullName: '',
        email: '',
        vehicle: DriverVehicleEntity(
          type: params.vehicleType,
          makerType: params.vehicleMakerType,
          plateNumber: params.vehiclePlateNumber,
        ),
      ),
    );
    return Right(ProfileUpdateResult(driver: driver!, message: 'Saved'));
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

/// Registers what auth, settings and earnings screens resolve from GetIt, backed by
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
    ..registerSingleton<BaseDriverPermissionService>(
      FakeDriverPermissionService(),
    )
    // As in the app (inject_auth): the dashboard reads the driver's photo.
    ..registerSingleton<AuthUseCase>(useCase)
    ..registerFactory(() => LoginBloc(authUseCase: useCase))
    ..registerFactory(() => SignUpBloc(authUseCase: useCase))
    ..registerFactory(() => VerifyOtpBloc(authUseCase: useCase))
    ..registerFactory(() => ForgotPasswordBloc(authUseCase: useCase))
    ..registerFactory(() => ResetPasswordBloc(authUseCase: useCase))
    ..registerFactory(
      () => VehicleDetailsBloc(
        authUseCase: useCase,
        profileUseCase: ProfileUseCase(FakeProfileRepository(repo)),
      ),
    )
    ..registerFactory(() => LogoutCubit(authUseCase: useCase))
    ..registerFactory(() => SettingsCubit(authUseCase: useCase))
    ..registerFactory(
      () => DriverDetailsCubit(
        profileUseCase: ProfileUseCase(FakeProfileRepository(repo)),
        authUseCase: useCase,
      ),
    )
    ..registerFactory(
      () => ChangeContactCubit(
        profileUseCase: ProfileUseCase(FakeProfileRepository(repo)),
        authUseCase: useCase,
      ),
    )
    ..registerFactory(() => ChangePasswordCubit(authUseCase: useCase))
    ..registerFactory(() => DeleteAccountCubit(authUseCase: useCase))
    ..registerFactory(
      () => UnreadChatsCubit(
        chatUseCase: ChatUseCase(FakeChatRepository()..unreadCount = 2),
      ),
    )
    ..registerFactory(
      () => PeerUnreadCubit(
        chatUseCase: ChatUseCase(
          FakeChatRepository()
            ..peerUnread = const PeerUnreadCount(unreadMessages: 2),
        ),
      ),
    )
    ..registerFactory(
      () => EarningsCubit(
        earningsUseCase: EarningsUseCase(FakeEarningsRepository()),
      ),
    )
    ..registerFactory(() => RideOfferCubit(rideUpdates: fakeRideUpdates()))
    ..registerFactory(
      () => OngoingRidesCubit(
        ridesUseCase: RidesUseCase(FakeRidesRepository()),
        rideUpdates: fakeRideUpdates(),
      ),
    )
    ..registerFactory(
      () => UpcomingRidesCubit(
        ridesUseCase: RidesUseCase(FakeRidesRepository()),
        rideUpdates: fakeRideUpdates(),
      ),
    )
    ..registerFactory(
      () => RideAssignmentCubit(
        ridesUseCase: RidesUseCase(FakeRidesRepository()),
        rideUpdates: fakeRideUpdates(),
      ),
    )
    ..registerFactory(StaleHistoryCubit.new)
    ..registerFactory(StaleEarningsCubit.new)
    ..registerFactoryParam<HistoryRidesCubit, TripHistoryTab, void>(
      (tab, _) => HistoryRidesCubit(
        tab: tab,
        ridesUseCase: RidesUseCase(FakeRidesRepository()),
      ),
    );
  return repo;
}

Widget authApp(Widget home) => MaterialApp(
  theme: AppLightTheme.theme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
