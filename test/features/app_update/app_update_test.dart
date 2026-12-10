import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/features/app_update/data/data_sources/remote/app_update_remote_data_source.dart';
import 'package:driver_lux_enroute/features/app_update/data/models/app_update_status_model.dart';
import 'package:driver_lux_enroute/features/app_update/domain/entities/app_version_check_params.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeApiService implements ApiService {
  _FakeApiService(this.body);

  final Object? body;
  String? url;
  Map<String, dynamic>? query;

  @override
  Future<dynamic> getApiService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    CancelToken? cancelToken,
  }) async {
    this.url = url;
    query = queryParams;
    return body;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const params = AppVersionCheckParams(
    version: '1.0.0',
    platform: AppVersionPlatform.ios,
  );

  group('AppUpdateType.fromFlags', () {
    test('force wins over optional', () {
      expect(
        AppUpdateType.fromFlags(forceUpdate: true, optionalUpdate: true),
        AppUpdateType.force,
      );
      expect(
        AppUpdateType.fromFlags(forceUpdate: false, optionalUpdate: true),
        AppUpdateType.optional,
      );
      expect(
        AppUpdateType.fromFlags(forceUpdate: false, optionalUpdate: false),
        AppUpdateType.none,
      );
    });
  });

  test('AppVersionPlatform maps role × platform to appType', () {
    String key(AppRole role, {required bool isIos}) =>
        AppVersionPlatform.of(role: role, isIos: isIos).apiKey;
    expect(key(AppRole.customer, isIos: false), 'android');
    expect(key(AppRole.customer, isIos: true), 'ios');
    expect(key(AppRole.driver, isIos: false), 'androidD');
    expect(key(AppRole.driver, isIos: true), 'iosD');
  });

  test('model parses every field and round-trips', () {
    final model = AppUpdateStatusModel.fromJson(const {
      'forceUpdate': true,
      'optionalUpdate': 'false',
      'message': 'Please update to continue',
    });
    expect(model.forceUpdate, isTrue);
    expect(model.optionalUpdate, isFalse);
    expect(model.message, 'Please update to continue');
    expect(model.type, AppUpdateType.force);
    expect(
      AppUpdateStatusModel.fromJson(model.toJson()).message,
      model.message,
    );
    expect(
      AppUpdateStatusModel.fromJson(const {'message': ''}).message,
      isNull,
    );
  });

  group('checkVersion', () {
    test('sends v and appType; reads flags from data', () async {
      final api = _FakeApiService(const {
        'statusCode': 200,
        'message': 'Success',
        'data': {'forceUpdate': false, 'optionalUpdate': true, 'message': 'Hi'},
      });
      final status = await AppUpdateRemoteDataSourceImpl(api)
          .checkVersion(params);
      expect(api.url, ApiEndpoints.versionCheck);
      expect(api.query, {'v': '1.0.0', 'appType': 'ios'});
      expect(status.type, AppUpdateType.optional);
      expect(status.message, 'Hi');
    });

    test('reads flags from an unwrapped body', () async {
      final status = await AppUpdateRemoteDataSourceImpl(
        _FakeApiService(const {'forceUpdate': true, 'optionalUpdate': false}),
      ).checkVersion(params);
      expect(status.type, AppUpdateType.force);
    });

    test('a non-map body means no update', () async {
      final status = await AppUpdateRemoteDataSourceImpl(_FakeApiService(null))
          .checkVersion(params);
      expect(status.type, AppUpdateType.none);
    });
  });
}
