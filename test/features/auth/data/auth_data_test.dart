import 'dart:io';

import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/constants/key_constants.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/features/auth/data/data_sources/local/auth_local_data_source.dart';
import 'package:driver_lux_enroute/features/auth/data/data_sources/remote/auth_remote_data_source.dart';
import 'package:driver_lux_enroute/features/auth/data/models/driver_model.dart';
import 'package:driver_lux_enroute/features/auth/data/models/session_model.dart';
import 'package:driver_lux_enroute/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:driver_lux_enroute/features/auth/data/services/auth_service.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/change_password_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/driver_entity.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/login_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/register_driver_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/resend_otp_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/reset_password_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/sign_up_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/user_availability_param.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/verify_otp_param.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import '../../../support/fake_app_badge_service.dart';
import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_notification_service.dart';
import '../../../support/in_memory_hydrated_storage.dart';

const _session = SessionModel(
  accessToken: 'access-1',
  refreshToken: 'refresh-1',
  driver: DriverModel(id: '1', fullName: 'Alex', email: 'a@b.co'),
);

const _signUp = SignUpParams(
  fullName: ' Dev Driver ',
  email: ' dev@x.co ',
  phone: '15551234567',
  password: 'Secret#1',
);

/// Every document, as local paths (before upload) or URLs (after).
Map<DriverDocument, String> _documents(String prefix) => {
  for (final d in DriverDocument.values) d: '$prefix/${d.name}.jpg',
};

RegisterDriverParams _register(Map<DriverDocument, String> documents) =>
    RegisterDriverParams(
      account: _signUp.withOtpToken('482913'),
      vehicleType: VehicleType.businessSuv,
      vehicleMakerType: ' Mercedes ',
      vehiclePlateNumber: ' 7ABC123 ',
      vehicleName: ' Mercedes E-Class ',
      registrationNumber: ' ABC123 ',
      documents: documents,
      expiries: {
        DriverDocument.drivingLicense: DateTime(2027, 1, 31),
        DriverDocument.insuranceImage: DateTime(2028, 2, 9),
      },
      hasAirportPermit: true,
    );

/// The driver profile fields from the API doc (no response example yet).
const _driverJson = <String, dynamic>{
  'driverId': 'd-1',
  '_id': 'mongo-1',
  'fullName': 'Jane Driver',
  'email': 'driver@example.com',
  'mobile': '+15551234567',
  'status': 'active',
  'profilePic': 'https://x.co/pic.jpg',
  'drivingLicense': 'https://x.co/dl.jpg',
  'vehicleRegistrationImage': 'https://x.co/reg.jpg',
  'insuranceImage': 'https://x.co/ins.jpg',
  'tcpCertificate': 'https://x.co/tcp.jpg',
  'idCardInsurance': 'https://x.co/idc.jpg',
  'vehicleInspection': 'https://x.co/insp.jpg',
  'vehicleType': 'sedan',
  'vehicleName': 'Mercedes E-Class',
  'vehicleImage': 'https://x.co/car.jpg',
  'vehicleMakerType': 'Mercedes',
  'vehiclePlateNumber': '7ABC123',
  'vehicleRegistrationNumber': 'ABC123',
  'vehicleRegistrationExpiry': '01-31-2027',
  'insuranceExpiry': '01-31-2027',
  'drivingLicenseExpiry': '01-31-2027',
  'isAirportImage': true,
  'airportImage': 'https://x.co/air.jpg',
  'currentLocation': {'lat': 30.7, 'lng': 76.7},
  'version': '1.0.0',
  'creationDate': '2026-12-01T10:00:00.000Z',
  'insertDate': 1764583200,
  'rateCount': 1,
  'rateValue': 5,
  'isOnline': true,
  'lastSeen': 1764583300,
  'currentLocationUpdatedAt': 1764583400,
  'receiveFcms': false,
  'deletedMobile': '',
  'deletedEmail': '',
  'deletedAt': 0,
  'deletedBy': '',
  '__v': 0,
};

class _FakeAppInfo implements BaseAppInfoService {
  const _FakeAppInfo();

  @override
  String get version => '1.2.3';

  @override
  String get packageName => 'com.luxenroute.driver.dev';

  @override
  String? get androidCertSha1 => null;
}

class _FakeRemote implements AuthRemoteDataSource {
  Exception? error;
  final registered = <RegisterDriverParams>[];

  @override
  Future<SessionModel> login(LoginParams params) async {
    if (error != null) throw error!;
    return _session;
  }

  @override
  Future<String> register(RegisterDriverParams params) async {
    if (error != null) throw error!;
    registered.add(params);
    return 'Driver registered';
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Returns `https://cdn/<file name>`; fails for paths containing [failOn].
class _FakeUpload implements BaseFileUploadService {
  _FakeUpload({this.failOn});

  final String? failOn;
  final uploaded = <String>[];

  @override
  Future<String> uploadImage(
    String filePath, {
    bool waitForStorage = false,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async {
    final fail = failOn;
    if (fail != null && filePath.contains(fail)) {
      throw const FetchDataException('Upload failed');
    }
    uploaded.add(filePath);
    return 'https://cdn/${filePath.split('/').last}';
  }
}

void main() {
  late Directory dir;
  late BaseStorageService storage;
  late AuthLocalDataSource local;

  setUpAll(() {
    EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    );
  });

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('auth_test');
    Hive.init(dir.path);
    FlutterSecureStorage.setMockInitialValues({});
    storage = await HiveStorageService(cacheStorage: InMemoryHydratedStorage())
        .init();
    local = AuthLocalDataSourceImpl(storage);
  });

  tearDown(() async {
    await Hive.close();
    await dir.delete(recursive: true);
  });

  AuthService service(FakeHttpAdapter adapter) => AuthService(
    local,
    storage,
    FakeAppBadgeService(),
    refreshDio: Dio()..httpClientAdapter = adapter,
  );

  AuthRepositoryImpl repository(
    AuthService auth,
    _FakeRemote remote, [
    _FakeUpload? upload,
  ]) => AuthRepositoryImpl(
    remote: remote,
    authService: auth,
    fileUpload: upload ?? _FakeUpload(),
  );

  test('session JSON round-trips', () {
    expect(SessionModel.fromJson(_session.toJson()), _session);
    expect(SessionModel.fromJson({'data': _session.toJson()}), _session);
  });

  test('driver model reads every documented field and round-trips', () {
    final driver = DriverModel.fromJson(_driverJson);
    expect(driver.id, 'd-1');
    expect(driver.fullName, 'Jane Driver');
    expect(driver.status, 'active');
    expect(driver.profilePic, 'https://x.co/pic.jpg');
    expect(driver.documents, hasLength(DriverDocument.values.length));
    expect(driver.documents[DriverDocument.tcpCertificate], contains('tcp'));
    expect(
      driver.vehicle,
      const DriverVehicleEntity(
        type: VehicleType.sedan,
        name: 'Mercedes E-Class',
        makerType: 'Mercedes',
        plateNumber: '7ABC123',
        registrationNumber: 'ABC123',
        registrationExpiry: '01-31-2027',
        insuranceExpiry: '01-31-2027',
        drivingLicenseExpiry: '01-31-2027',
        hasAirportPermit: true,
      ),
    );
    expect(driver.currentLocation?.latitude, 30.7);
    expect(driver.createdAt, isNotNull);
    expect(driver.insertedAt, isNotNull);
    expect(driver.rating, const DriverRatingEntity(count: 1, value: 5));
    expect(driver.isOnline, isTrue);
    expect(driver.lastSeen, isNotNull);
    expect(driver.currentLocationUpdatedAt, isNotNull);
    expect(driver.receiveFcms, isFalse);
    expect(driver.deletion, const DriverDeletionEntity());
    expect(driver.deletion.isDeleted, isFalse);
    expect(DriverModel.fromJson(driver.toJson()), driver);
  });

  test('driver model: empty values and a missing driverId', () {
    final driver = DriverModel.fromJson(const {
      '_id': 'mongo-1',
      'profilePic': '',
      'vehicleType': 'unknown',
      'insertDate': 0,
    });
    expect(driver.id, 'mongo-1');
    expect(driver.profilePic, isNull);
    expect(driver.documents, isEmpty);
    expect(driver.vehicle.type, isNull);
    expect(driver.insertedAt, isNull);
    expect(driver.rating, const DriverRatingEntity());
    expect(driver.receiveFcms, isTrue);
    expect(driver.clearedDocuments, {DriverDocument.profilePic});
  });

  test('merge: a document sent empty is removed, a missing one is kept', () {
    final stored = DriverModel.fromJson(const {
      'driverId': 'd-1',
      'vehicleImage': 'https://cdn/vehicle.png',
      'profilePic': 'https://cdn/me.png',
    });
    final merged = stored.mergedWith(
      DriverModel.fromJson(const {'driverId': 'd-1', 'vehicleImage': ''}),
    );
    expect(merged.documents[DriverDocument.vehicleImage], isNull);
    expect(merged.profilePic, 'https://cdn/me.png');
    expect(merged.clearedDocuments, isEmpty);
  });

  test('startSession persists; a new service restores it on init', () async {
    final first = service(FakeHttpAdapter.fixed(200, {}));
    await first.startSession(_session);
    expect(first.authState.value, isTrue);

    final restarted = service(FakeHttpAdapter.fixed(200, {}));
    await restarted.init();
    expect(restarted.isAuthenticated, isTrue);
    expect(restarted.token, 'access-1');
    expect(restarted.session?.driver.fullName, 'Alex');
  });

  test('a stored session of the wrong shape reads as signed out', () async {
    await storage.setSecureString(KeyConstants.authSession, '[1, 2]');
    expect(await local.readSession(), isNull);
    await storage.setSecureString(KeyConstants.authSession, '{not json');
    expect(await local.readSession(), isNull);
    await storage.setSecureString(
      KeyConstants.authSession,
      '{"accessToken": 5, "driver": "x"}',
    );
    expect(await local.readSession(), isNull);
  });

  test(
    'refreshToken updates tokens via the bare Dio; failure returns false',
    () async {
      final auth = service(
        FakeHttpAdapter.fixed(200, {
          'accessToken': 'access-2',
          'refreshToken': 'refresh-2',
        }),
      );
      await auth.startSession(_session);
      expect(await auth.refreshToken(), isTrue);
      expect(auth.token, 'access-2');

      final failing = service(
        FakeHttpAdapter.fixed(401, {'message': 'expired'}),
      );
      await failing.startSession(_session);
      expect(await failing.refreshToken(), isFalse);
    },
  );

  test('clearSession signs out and wipes the stored session', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    await auth.startSession(_session);
    await auth.clearSession();
    expect(auth.authState.value, isFalse);
    expect(await local.readSession(), isNull);
  });

  test('repository: login starts the session; errors become Left', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    final remote = _FakeRemote();
    final repo = repository(auth, remote);
    const params = LoginParams(email: 'a@b.co', password: 'x');

    expect((await repo.login(params)).isRight(), isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(repo.currentDriver?.id, '1');

    remote.error = const BadRequestException('Your account is not active');
    final result = await repo.login(params);
    expect(
      result.fold((e) => e.toString(), (_) => ''),
      'Your account is not active',
    );
  });

  test('repository: registerDriver uploads every image, registers with the '
      'URLs and does not sign in', () async {
    final auth = service(FakeHttpAdapter.fixed(200, {}));
    final remote = _FakeRemote();
    final upload = _FakeUpload();
    final repo = repository(auth, remote, upload);

    final result = await repo.registerDriver(_register(_documents('/tmp')));

    expect(result.fold((e) => '$e', (m) => m), 'Driver registered');
    expect(upload.uploaded, hasLength(DriverDocument.values.length));
    expect(
      remote.registered.single.documents[DriverDocument.drivingLicense],
      'https://cdn/drivingLicense.jpg',
    );
    expect(auth.isAuthenticated, isFalse);
  });

  test(
    'repository: a failed upload is a Left and nothing is registered',
    () async {
      final auth = service(FakeHttpAdapter.fixed(200, {}));
      final remote = _FakeRemote();
      final repo = repository(auth, remote, _FakeUpload(failOn: 'tcp'));

      final result = await repo.registerDriver(_register(_documents('/tmp')));

      expect(result.fold((e) => '$e', (_) => ''), 'Upload failed');
      expect(remote.registered, isEmpty);
    },
  );

  group('driver API', () {
    AuthRemoteDataSourceImpl remote(FakeHttpAdapter adapter) =>
        AuthRemoteDataSourceImpl(
          DioApiService(dio: Dio()..httpClientAdapter = adapter),
          const _FakeAppInfo(),
          FakeNotificationService(),
          FakeLocationService(),
        );
    const params = LoginParams(email: ' dev@x.co ', password: 'Secret#1');
    const body = {'statusCode': 200, 'message': 'Success', 'data': _driverJson};

    test('login reads the token header and maps the driver', () async {
      final adapter = FakeHttpAdapter.fixed(
        200,
        body,
        responseHeaders: {
          'authorization': ['jwt-1'],
        },
      );
      final session = await remote(adapter).login(params);

      expect(adapter.requests.single.path, '/api/v1/auth/driver/login');
      expect(adapter.requests.single.data, {
        'email': 'dev@x.co',
        'password': 'Secret#1',
        'deviceToken': 'fcm-token',
        'version': '1.2.3',
      });
      expect(session.accessToken, 'jwt-1');
      expect(session.refreshToken, isEmpty);
      expect(session.driver, DriverModel.fromJson(_driverJson));
    });

    test('login fails when the token header is missing', () {
      expect(
        remote(FakeHttpAdapter.fixed(200, body)).login(params),
        throwsA(isA<DataFormatException>()),
      );
    });

    test('forgot password sends a DFP code to the mobile', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Verification code generated successfully',
      });
      final message = await remote(adapter).forgotPassword(' 15551234567 ');
      expect(message, 'Verification code generated successfully');
      expect(adapter.requests.single.path, ApiEndpoints.otpCreate);
      expect(adapter.requests.single.data, {
        'mobile': '+15551234567',
        'type': 'DFP',
      });
    });

    test(
      'check availability posts email + mobile to the driver endpoint',
      () async {
        final adapter = FakeHttpAdapter.fixed(200, {
          'statusCode': 200,
          'message': 'Success',
          'data': 'Continue for OTP.',
        });
        final message = await remote(adapter).checkUserAvailability(
          UserAvailabilityParams(email: _signUp.email, mobile: _signUp.phone),
        );
        expect(message, 'Continue for OTP.');
        expect(adapter.requests.single.path, '/api/v1/driver/verify');
        expect(adapter.requests.single.data, {
          'email': 'dev@x.co',
          'mobile': '+15551234567',
        });
      },
    );

    test('a taken mobile surfaces the server reason', () async {
      final adapter = FakeHttpAdapter.fixed(400, {
        'statusCode': 400,
        'message': 'Failure',
        'data': 'Mobile number already registered',
      });
      await expectLater(
        remote(adapter).checkUserAvailability(
          UserAvailabilityParams(email: _signUp.email, mobile: _signUp.phone),
        ),
        throwsA(predicate((e) => '$e' == 'Mobile number already registered')),
      );
    });

    test('register posts the account, vehicle and document URLs', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Driver registered, pending approval',
      });
      final message = await remote(adapter)
          .register(_register(_documents('https://cdn')));

      expect(message, 'Driver registered, pending approval');
      expect(adapter.requests.single.path, '/api/v1/driver');
      expect(adapter.requests.single.data, {
        'fullName': 'Dev Driver',
        'email': 'dev@x.co',
        'mobile': '+15551234567',
        'password': 'Secret#1',
        'otpToken': 482913,
        'deviceToken': 'fcm-token',
        'version': '1.2.3',
        'vehicleType': 'businessSuv',
        'vehicleMakerType': 'Mercedes',
        'vehiclePlateNumber': '7ABC123',
        'vehicleName': 'Mercedes E-Class',
        'vehicleRegistrationNumber': 'ABC123',
        'profilePic': 'https://cdn/profilePic.jpg',
        'vehicleImage': 'https://cdn/vehicleImage.jpg',
        'drivingLicense': 'https://cdn/drivingLicense.jpg',
        'vehicleRegistrationImage': 'https://cdn/vehicleRegistrationImage.jpg',
        'insuranceImage': 'https://cdn/insuranceImage.jpg',
        'tcpCertificate': 'https://cdn/tcpCertificate.jpg',
        'idCardInsurance': 'https://cdn/idCardInsurance.jpg',
        'vehicleInspection': 'https://cdn/vehicleInspection.jpg',
        'airportImage': 'https://cdn/airportImage.jpg',
        'drivingLicenseExpiry': '01-31-2027',
        'insuranceExpiry': '02-09-2028',
        'isAirportImage': true,
        'currentLocation': {'lat': 40.75, 'lng': -73.98},
      });
    });

    test('register leaves unset optional fields out', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'ok',
      });
      await AuthRemoteDataSourceImpl(
        DioApiService(dio: Dio()..httpClientAdapter = adapter),
        const _FakeAppInfo(),
        FakeNotificationService(),
        FakeLocationService(point: null),
      ).register(
        RegisterDriverParams(
          account: _signUp.withOtpToken('482913'),
          vehicleMakerType: 'Mercedes',
          vehiclePlateNumber: '7ABC123',
          documents: const {
            DriverDocument.drivingLicense: 'https://cdn/dl.jpg',
          },
        ),
      );

      final body = adapter.requests.single.data as Map<String, dynamic>;
      for (final key in [
        'vehicleType',
        'vehicleName',
        'vehicleRegistrationNumber',
        'vehicleImage',
        'drivingLicenseExpiry',
        'airportImage',
        'currentLocation',
      ]) {
        expect(body.containsKey(key), isFalse, reason: key);
      }
      expect(body['isAirportImage'], isFalse);
    });

    test('OTP create / verify for a driver profile update use DU', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': {'token': 482913, 'type': 'DU'},
      });
      await remote(adapter).resendOtp(
        const ResendOtpParams(
          email: ' new@example.com ',
          purpose: OtpPurpose.updateUser,
        ),
      );
      await remote(adapter).verifyOtp(
        const VerifyOtpParams(
          email: 'new@example.com',
          otp: '1234',
          purpose: OtpPurpose.updateUser,
        ),
      );
      expect(adapter.requests.first.data, {
        'email': 'new@example.com',
        'type': 'DU',
      });
      expect(adapter.requests.last.data, {
        'email': 'new@example.com',
        'otp': 1234,
        'type': 'DU',
      });
    });

    test('verify sign-up code (DR) returns data.token', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': {'token': 4866266, 'type': 'DR'},
      });
      final token = await remote(adapter).verifyOtp(
        const VerifyOtpParams(
          mobile: '15551234567',
          otp: '1234',
          purpose: OtpPurpose.signUp,
        ),
      );
      expect(token, '4866266');
      expect(adapter.requests.single.path, ApiEndpoints.otpVerify);
      expect(adapter.requests.single.data, {
        'mobile': '+15551234567',
        'otp': 1234,
        'type': 'DR',
      });
    });

    test('reset password posts to the driver endpoint', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Password reset',
      });
      await remote(adapter).resetPassword(
        const ResetPasswordParams(
          mobile: '+15551234567',
          resetToken: '482913',
          password: 'Secret#1',
        ),
      );
      expect(
        adapter.requests.single.path,
        '/api/v1/auth/driver/password/reset/mobile',
      );
      expect(adapter.requests.single.data, {
        'mobile': '+15551234567',
        'newPassword': 'Secret#1',
        'otpToken': 482913,
      });
    });

    test('change password posts old/new to the driver endpoint', () async {
      final adapter = FakeHttpAdapter.fixed(200, {
        'statusCode': 200,
        'message': 'Success',
        'data': 'Password changed',
      });
      final message = await remote(adapter).changePassword(
        const ChangePasswordParams(
          oldPassword: 'Secret#1',
          newPassword: 'Secret#2',
        ),
      );
      expect(adapter.requests.single.method, 'POST');
      expect(
        adapter.requests.single.path,
        '/api/v1/auth/driver/password/change',
      );
      expect(adapter.requests.single.data, {
        'oldPassword': 'Secret#1',
        'newPassword': 'Secret#2',
      });
      expect(message, 'Password changed');
    });
  });
}
