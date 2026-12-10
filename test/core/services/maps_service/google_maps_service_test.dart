import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/app_info_service/base_app_info_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_env_values.dart';

/// Records the headers of the last `POST` and answers with no routes.
class _FakeApiService implements ApiService {
  Map<String, dynamic>? headers;

  @override
  Future<dynamic> postApiService({
    required String url,
    Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    this.headers = headers;
    return const <String, dynamic>{};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAppInfo implements BaseAppInfoService {
  const _FakeAppInfo(this.androidCertSha1);

  @override
  final String? androidCertSha1;

  @override
  String get packageName => 'com.luxenroute.driver.dev';

  @override
  String get version => '1.0.0';
}

void main() {
  const a = GeoPoint(30.7, 76.7);
  const b = GeoPoint(30.8, 76.8);
  const sha1 = 'AB12CD34EF56AB12CD34EF56AB12CD34EF56AB12';

  setUpAll(() {
    EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    );
  });

  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('Android sends the package and signing-cert SHA-1', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final api = _FakeApiService();
    await GoogleMapsService(api, const _FakeAppInfo(sha1)).route(a, b);
    expect(
      api.headers?[GoogleMapsEndpoints.androidPackageHeader],
      'com.luxenroute.driver.dev',
    );
    expect(api.headers?[GoogleMapsEndpoints.androidCertHeader], sha1);
  });

  test('Android omits the cert header when the SHA-1 is unknown', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final api = _FakeApiService();
    await GoogleMapsService(api, const _FakeAppInfo(null)).route(a, b);
    expect(
      api.headers?.containsKey(GoogleMapsEndpoints.androidCertHeader),
      isFalse,
    );
  });

  test('iOS sends the bundle ID only', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    final api = _FakeApiService();
    await GoogleMapsService(api, const _FakeAppInfo(sha1)).route(a, b);
    expect(
      api.headers?[GoogleMapsEndpoints.iosBundleHeader],
      'com.luxenroute.driver.dev',
    );
    expect(
      api.headers?.containsKey(GoogleMapsEndpoints.androidCertHeader),
      isFalse,
    );
  });
}
