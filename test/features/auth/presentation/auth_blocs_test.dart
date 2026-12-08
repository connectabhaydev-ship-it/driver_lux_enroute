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
import 'package:driver_lux_enroute/features/settings/domain/entities/update_vehicle_param.dart';
import 'package:driver_lux_enroute/features/settings/domain/use_cases/profile_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';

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

VehicleDetailsBloc _vehicleBloc(_FakeRepo repo, FakeProfileRepository p) =>
    VehicleDetailsBloc(
      authUseCase: AuthUseCase(repo),
      profileUseCase: ProfileUseCase(p),
    );

void main() {
  late _FakeRepo repo;
  late FakeProfileRepository profiles;
  setUp(() {
    repo = _FakeRepo();
    profiles = FakeProfileRepository(RecordingAuthRepository());
  });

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
      final bloc = _vehicleBloc(repo, profiles)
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
      // The airport permit is left out while it isn't ticked.
      expect(params.documents, hasLength(DriverDocument.values.length - 1));
      expect(params.hasAirportPermit, isFalse);
      await bloc.close();
    });

    test('registers with only the API-required images and no type', () async {
      final bloc = _vehicleBloc(repo, profiles);
      for (final d in DriverDocument.values.where((d) => d.isRequired)) {
        bloc.add(DocumentPicked(document: d, path: '/tmp/${d.name}.jpg'));
      }
      bloc.add(submit);
      await _settle();
      expect(bloc.state.apiStatus, ApiStatus.success);
      expect(repo.registered.single.vehicleType, isNull);
      await bloc.close();
    });

    test('a ticked airport permit needs its image, then sends it', () async {
      final bloc = filled()
        ..add(const AirportPermitToggled(true))
        ..add(
          ExpiryPicked(
            document: DriverDocument.drivingLicense,
            date: DateTime(2027, 1, 31),
          ),
        );
      await _settle();
      expect(bloc.state.missingDocument, isNull);
      bloc.add(submit);
      await _settle();
      final params = repo.registered.single;
      expect(params.hasAirportPermit, isTrue);
      expect(params.documents, contains(DriverDocument.airportImage));
      expect(
        params.expiries[DriverDocument.drivingLicense],
        DateTime(2027, 1, 31),
      );

      final empty = _vehicleBloc(repo, profiles)
        ..add(const AirportPermitToggled(true));
      for (final d in DriverDocument.values.where((d) => d.isRequired)) {
        empty.add(DocumentPicked(document: d, path: '/tmp/${d.name}.jpg'));
      }
      await _settle();
      expect(empty.state.missingDocument, DriverDocument.airportImage);
      await bloc.close();
      await empty.close();
    });

    test('starts with no vehicle type and keeps the one picked', () async {
      final bloc = _vehicleBloc(repo, profiles);
      expect(bloc.state.vehicleType, isNull);

      bloc.add(const VehicleTypeSelected(VehicleType.suv));
      await _settle();
      expect(bloc.state.vehicleType, VehicleType.suv);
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

    test('a missing required image sends nothing', () async {
      final bloc = _vehicleBloc(repo, profiles)
        ..add(const VehicleTypeSelected(VehicleType.sedan))
        ..add(
          const DocumentPicked(
            document: DriverDocument.profilePic,
            path: '/tmp/p.jpg',
          ),
        )
        ..add(submit);
      await _settle();
      expect(bloc.state.missingDocument, DriverDocument.idCardInsurance);
      expect(bloc.state.apiStatus, ApiStatus.initial);
      expect(repo.registered, isEmpty);
      await bloc.close();
    });

    group('Settings edit', () {
      const stored = DriverEntity(
        id: 'd1',
        fullName: 'Alex',
        email: 'a@b.co',
        documents: {DriverDocument.drivingLicense: 'https://x.co/dl.jpg'},
        vehicle: DriverVehicleEntity(
          type: VehicleType.sedan,
          makerType: 'Mercedes',
          plateNumber: '7ABC123',
          name: 'E-Class',
          drivingLicenseExpiry: '01-31-2027',
        ),
      );

      UpdateVehicleParams unchangedText(VehicleDetailsBloc bloc) =>
          bloc.changes(
            vehicleMakerType: 'Mercedes',
            vehiclePlateNumber: '7ABC123',
            vehicleName: 'E-Class',
            registrationNumber: '',
          );

      test('nothing edited gives no changes', () async {
        final bloc = _vehicleBloc(repo, profiles)
          ..add(const VehicleDetailsPrefilled(stored));
        await _settle();
        expect(unchangedText(bloc).isEmpty, isTrue);
        await bloc.close();
      });

      test('a removed stored image is sent as removed', () async {
        final bloc = _vehicleBloc(repo, profiles)
          ..add(const VehicleDetailsPrefilled(stored))
          ..add(const DocumentRemoved(DriverDocument.drivingLicense));
        await _settle();
        final changes = unchangedText(bloc);
        expect(changes.removedDocuments, {DriverDocument.drivingLicense});
        expect(bloc.state.missingDocument, isNotNull);
        await bloc.close();
      });

      test('sends only the changed fields, then succeeds', () async {
        final bloc = _vehicleBloc(repo, profiles)
          ..add(const VehicleDetailsPrefilled(stored))
          ..add(const VehicleTypeSelected(VehicleType.suv))
          ..add(
            const DocumentPicked(
              document: DriverDocument.vehicleImage,
              path: '/tmp/car.jpg',
            ),
          )
          ..add(
            ExpiryPicked(
              document: DriverDocument.insuranceImage,
              date: DateTime(2028, 2, 1),
            ),
          );
        await _settle();
        final changes = bloc.changes(
          vehicleMakerType: 'Mercedes',
          vehiclePlateNumber: ' 9XYZ999 ',
          vehicleName: 'E-Class',
          registrationNumber: '',
        );
        expect(changes.vehicleType, VehicleType.suv);
        expect(changes.vehiclePlateNumber, '9XYZ999');
        expect(changes.vehicleMakerType, isNull);
        expect(changes.vehicleName, isNull);
        expect(changes.registrationNumber, isNull);
        expect(changes.hasAirportPermit, isNull);
        expect(changes.documents.keys, [DriverDocument.vehicleImage]);
        // The prefilled licence expiry is unchanged, so only insurance.
        expect(changes.expiries.keys, [DriverDocument.insuranceImage]);

        bloc.add(VehicleDetailsUpdated(changes));
        await _settle();
        expect(bloc.state.apiStatus, ApiStatus.success);
        expect(bloc.state.message, 'Saved');
        expect(profiles.vehicleUpdates.single, same(changes));
        expect(repo.registered, isEmpty);
        await bloc.close();
      });
    });
  });
}
