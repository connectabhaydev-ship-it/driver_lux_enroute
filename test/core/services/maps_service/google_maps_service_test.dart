import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/app_info_service/base_app_info_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/services/maps_service/maps_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_env_values.dart';

/// Records the headers of the last `POST` and answers with [response]
/// (no routes by default).
class _FakeApiService implements ApiService {
  _FakeApiService([this.response = const <String, dynamic>{}]);

  final Map<String, dynamic> response;
  Map<String, dynamic>? headers;

  @override
  Future<dynamic> postApiService({
    required String url,
    Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    this.headers = headers;
    return response;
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

  test('route reads the path, distance and drive time', () async {
    final api = _FakeApiService(const {
      'routes': [
        {
          // (38.5, -120.2) → (40.7, -120.95)
          'polyline': {'encodedPolyline': '_p~iF~ps|U_ulLnnqC'},
          'distanceMeters': 3219,
          'duration': '725s',
        },
      ],
    });
    final route = await GoogleMapsService(
      api,
      const _FakeAppInfo(null),
    ).route(a, b);
    expect(route.points, hasLength(2));
    expect(route.minutes, 12);
    expect(route.miles, closeTo(2, 0.01));
  });

  test('route without routes is none', () async {
    final route = await GoogleMapsService(
      _FakeApiService(),
      const _FakeAppInfo(null),
    ).route(a, b);
    expect(route, DrivingRoute.none);
  });
}
