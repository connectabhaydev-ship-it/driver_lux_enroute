import 'package:dartz/dartz.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/driver_entity.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/login_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/register_driver_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/resend_otp_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/session_entity.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/sign_up_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/verify_otp_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/repositories/auth_repository.dart';
import 'package:driver_lux_enroute/features/auth/domain/use_cases/auth_use_case.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/login/login_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/vehicle_details/vehicle_details_bloc.dart';
import 'package:driver_lux_enroute/features/auth/presentation/bloc/verify_otp/verify_otp_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

const _session = SessionEntity(
  accessToken: 'a',
  refreshToken: 'r',
  driver: DriverEntity(id: '1', fullName: 'Alex', email: 'a@b.co'),
);

const _account = SignUpParams(
  fullName: 'Alex',
  email: 'a@b.co',
  phone: '+15551234567',
  password: 'Secret#1',
  otpToken: '482913',
);

class _FakeRepo implements AuthRepository {
  Exception? error;

  Either<Exception, T> _result<T>(T value) =>
      error == null ? Right(value) : Left(error!);

  @override
  Future<Either<Exception, SessionEntity>> login(LoginParams params) async =>
      _result(_session);

  final verified = <VerifyOtpParams>[];
  final registered = <RegisterDriverParams>[];
  final resent = <ResendOtpParams>[];

  @override
  Future<Either<Exception, String>> verifyOtp(VerifyOtpParams params) async {
    verified.add(params);
    return _result('otp-token');
  }

  @override
  Future<Either<Exception, String>> resendOtp(ResendOtpParams params) async {
    resent.add(params);
    return _result('Code sent');
  }

  @override
  Future<Either<Exception, String>> registerDriver(
    RegisterDriverParams params,
  ) async {
    registered.add(params);
    return _result('Registered');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  late _FakeRepo repo;
  setUp(() => repo = _FakeRepo());

  test(
    'LoginBloc: loading → success; error shows the message; cancel is silent',
    () async {
      final bloc = LoginBloc(authUseCase: AuthUseCase(repo));
      final states = <ApiStatus>[];
      final sub = bloc.stream.listen((s) => states.add(s.apiStatus));

      bloc.add(const LoginSubmitted(email: 'a@b.co', password: 'x'));
      await _settle();
      expect(states, [ApiStatus.loading, ApiStatus.success]);

      repo.error = const BadRequestException('Account pending approval');
      bloc.add(const LoginSubmitted(email: 'a@b.co', password: 'y'));
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.error);
      expect(bloc.state.errorMessage, 'Account pending approval');

      repo.error = const RequestCancelledException();
      bloc.add(const LoginSubmitted(email: 'a@b.co', password: 'z'));
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.initial);
      expect(bloc.state.errorMessage, isNull);

      await sub.cancel();
      await bloc.close();
    },
  );

  for (final purpose in [OtpPurpose.signUp, OtpPurpose.resetPassword]) {
    test('VerifyOtpBloc: ${purpose.name} returns the token, and reuses it '
        'on a second submit instead of re-verifying', () async {
      final bloc = VerifyOtpBloc(authUseCase: AuthUseCase(repo));
      final event = VerifyOtpSubmitted(
        mobile: '+15551234567',
        otp: '1234',
        purpose: purpose,
      );
      bloc.add(event);
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.success);
      expect(bloc.state.otpToken, 'otp-token');
      expect(repo.verified.single.purpose.apiCode, purpose.apiCode);

      bloc.add(event);
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.success);
      expect(repo.verified, hasLength(1));
      await bloc.close();
    });
  }

  test(
    'VerifyOtpBloc: a repeated resend error is set again (toasts again)',
    () async {
      repo.error = const BadRequestException('Too many attempts');
      final bloc = VerifyOtpBloc(authUseCase: AuthUseCase(repo));
      final errors = <String?>[];
      final sub = bloc.stream.listen((s) => errors.add(s.errorMessage));
      const resend = ResendOtpRequested(
        mobile: '+15551234567',
        purpose: OtpPurpose.signUp,
      );
      bloc.add(resend);
      await _settle();
      bloc.add(resend);
      await _settle();
      expect(errors.where((e) => e == 'Too many attempts'), hasLength(2));
      await sub.cancel();
      await bloc.close();
    },
  );

  group('VehicleDetailsBloc', () {
    VehicleDetailsBloc filled() {
      final bloc = VehicleDetailsBloc(authUseCase: AuthUseCase(repo))
        ..add(const VehicleTypeSelected(VehicleType.suv));
      for (final d in DriverDocument.values) {
        bloc.add(DocumentPicked(document: d, path: '/tmp/${d.name}.jpg'));
      }
      return bloc;
    }

    const submit = VehicleDetailsSubmitted(
      account: _account,
      vehicleMakerType: 'Mercedes',
      vehiclePlateNumber: '7ABC123',
    );

    test('registers with the account, vehicle and picked images', () async {
      final bloc = filled()..add(submit);
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.success);
      expect(bloc.state.message, 'Registered');
      final params = repo.registered.single;
      expect(params.account.otpToken, '482913');
      expect(params.vehicleType, VehicleType.suv);
      expect(params.vehiclePlateNumber, '7ABC123');
      expect(params.documents, hasLength(DriverDocument.values.length));
      await bloc.close();
    });

    test('an upload / register failure shows the message', () async {
      repo.error = const FetchDataException('Upload failed');
      final bloc = filled()..add(submit);
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.error);
      expect(bloc.state.errorMessage, 'Upload failed');
      await bloc.close();
    });

    test('a missing image or vehicle type sends nothing', () async {
      final bloc = VehicleDetailsBloc(authUseCase: AuthUseCase(repo))
        ..add(const VehicleTypeSelected(VehicleType.sedan))
        ..add(
          const DocumentPicked(
            document: DriverDocument.profilePic,
            path: '/tmp/p.jpg',
          ),
        )
        ..add(submit);
      await _settle();
      expect(bloc.state.missingDocument, DriverDocument.drivingLicense);
      expect(bloc.state.apiStatus, ApiStatus.initial);
      expect(repo.registered, isEmpty);
      await bloc.close();
    });
  });
}
