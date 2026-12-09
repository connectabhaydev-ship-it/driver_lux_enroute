import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/features/auth/domain/entities/driver_entity.dart';
import 'package:driver_lux_enroute/features/settings/data/data_sources/remote/profile_remote_data_source.dart';
import 'package:driver_lux_enroute/features/settings/data/repositories/profile_repository_impl.dart';
import 'package:driver_lux_enroute/features/settings/domain/entities/update_profile_param.dart';
import 'package:driver_lux_enroute/features/settings/domain/entities/update_vehicle_param.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';

class _FakeUpload implements BaseFileUploadService {
  const _FakeUpload();

  @override
  Future<String> uploadImage(
    String filePath, {
    bool waitForStorage = false,
    ProgressCallback? onSendProgress,
    CancelToken? cancelToken,
  }) async => 'https://x.co/uploaded.jpg';
}

void main() {
  setUpAll(
    () => EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    ),
  );

  late RecordingAuthRepository auth;
  setUp(
    () => auth = RecordingAuthRepository()
      ..currentDriver = const DriverEntity(
        id: 'd1',
        fullName: 'Old Name',
        email: 'driver@example.com',
        mobile: '+15550000000',
        documents: {DriverDocument.drivingLicense: 'https://x.co/dl.jpg'},
      ),
  );

  ProfileRepositoryImpl repository(FakeHttpAdapter adapter) =>
      ProfileRepositoryImpl(
        remote: ProfileRemoteDataSourceImpl(
          DioApiService(dio: Dio()..httpClientAdapter = adapter),
        ),
        authRepository: auth,
        fileUploadService: const _FakeUpload(),
      );

  Map<String, dynamic> driverJson({String fullName = 'Jane'}) => {
    'driverId': 'd1',
    'fullName': fullName,
    'email': '',
    'profilePic': 'https://x.co/p.jpg',
  };

  test('PUTs /api/driver with only fullName', () async {
    final adapter = FakeHttpAdapter.fixed(200, {
      'message': 'Success',
      'data': driverJson(),
    });

    final result = await repository(adapter)
        .updateProfile(const UpdateProfileParams(fullName: ' Jane '));

    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.path, ApiEndpoints.updateProfile);
    expect(request.data, {'fullName': 'Jane'});
    expect(result.isRight(), isTrue);
  });

  test('merges the response into the session driver', () async {
    final adapter = FakeHttpAdapter.fixed(200, {
      'message': 'Success',
      'data': driverJson(),
    });

    await repository(adapter)
        .updateProfile(const UpdateProfileParams(fullName: 'Jane'));

    final driver = auth.currentDriver!;
    expect(auth.calls, contains('updateCurrentDriver'));
    expect(driver.fullName, 'Jane');
    // Empty or missing values keep the stored (login) data.
    expect(driver.email, 'driver@example.com');
    expect(driver.mobile, '+15550000000');
    expect(driver.profilePic, 'https://x.co/p.jpg');
    expect(
      driver.documents[DriverDocument.drivingLicense],
      'https://x.co/dl.jpg',
    );
  });

  test('a contact change sends the mobile and a numeric otpToken', () async {
    final adapter = FakeHttpAdapter.fixed(200, {'data': driverJson()});

    await repository(adapter).updateProfile(
      const UpdateProfileParams(mobile: '+15551112222', otpToken: '4321'),
    );

    final body = adapter.requests.single.data as Map<String, dynamic>;
    expect(body.keys, unorderedEquals(['mobile', 'otpToken']));
    expect(body['otpToken'], 4321);
  });

  test('a photo is uploaded, then only its URL is saved', () async {
    final adapter = FakeHttpAdapter.fixed(200, {'data': driverJson()});

    await repository(adapter).updateProfilePhoto('/tmp/p.jpg');

    expect(adapter.requests.single.data, {
      'profilePic': 'https://x.co/uploaded.jpg',
    });
  });

  test(
    'a vehicle update uploads new images and sends only set fields',
    () async {
      final adapter = FakeHttpAdapter.fixed(200, {'data': driverJson()});

      final result = await repository(adapter).updateVehicle(
        UpdateVehicleParams(
          vehicleType: VehicleType.suv,
          vehiclePlateNumber: ' 9XYZ999 ',
          documents: const {DriverDocument.vehicleImage: '/tmp/car.jpg'},
          removedDocuments: const {DriverDocument.insuranceImage},
          expiries: {DriverDocument.insuranceImage: DateTime(2028, 2, 1)},
          hasAirportPermit: false,
        ),
      );

      expect(result.isRight(), isTrue);
      final request = adapter.requests.single;
      expect(request.method, 'PUT');
      expect(request.path, ApiEndpoints.updateProfile);
      expect(request.data, {
        'vehicleType': 'suv',
        'vehiclePlateNumber': '9XYZ999',
        'insuranceImage': '',
        'vehicleImage': 'https://x.co/uploaded.jpg',
        'insuranceExpiry': '02-01-2028',
        'isAirportImage': false,
      });
      expect(auth.calls, contains('updateCurrentDriver'));
    },
  );

  test('a response without a driver is a Left', () async {
    final adapter = FakeHttpAdapter.fixed(200, {'message': 'Success'});

    final result = await repository(adapter)
        .updateProfile(const UpdateProfileParams(fullName: 'Jane'));

    expect(result.isLeft(), isTrue);
  });

  test('a server error is a Left', () async {
    final adapter = FakeHttpAdapter.fixed(500, {'message': 'boom'});

    final result = await repository(adapter)
        .updateProfile(const UpdateProfileParams(fullName: 'Jane'));

    expect(result.isLeft(), isTrue);
  });
}
