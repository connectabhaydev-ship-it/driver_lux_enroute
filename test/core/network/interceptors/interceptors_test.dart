import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/services/logger_service/logger_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_service.dart';
import '../../../support/fake_env_values.dart';
import '../../../support/fake_http_adapter.dart';
import '../../../support/recording_logger.dart';

/// Builds the same chain as `injection_container.dart`, against a fake backend.
({ApiService api, FakeHttpAdapter adapter, List<String?> expiredMessages})
_build({
  required FakeAuthService? auth,
  required FakeResponse Function(RequestOptions) backend,
  bool online = true,
  List<String>? events,
}) {
  final dio = Dio();
  final adapter = FakeHttpAdapter(backend);
  dio.httpClientAdapter = adapter;
  final expired = <String?>[];
  final authToken = AuthTokenInterceptor(token: () => auth?.token);
  final api = DioApiService(
    dio: dio,
    interceptors: [
      ConnectivityInterceptor(isConnected: () => online),
      authToken,
      UnauthorizedInterceptor(
        dio: dio,
        authService: () => auth,
        onSessionEnding: () async =>
            events?.add('ending:${auth?.clearSessionCalls}'),
        onSessionExpired: (message) {
          events?.add('expired:${auth?.clearSessionCalls}');
          authToken.cancelInFlight();
          expired.add(message);
        },
      ),
      LoggingInterceptor(),
    ],
  );
  return (api: api, adapter: adapter, expiredMessages: expired);
}

/// Accepts only the raw token `valid`, otherwise 401.
FakeResponse _acceptsValidToken(RequestOptions o) =>
    o.headers['Authorization'] == 'valid'
    ? (status: 200, body: {'ok': true})
    : (status: 401, body: {'message': 'Token expired'});

void main() {
  late RecordingLogger logger;

  setUpAll(() {
    EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    );
  });

  setUp(() {
    logger = RecordingLogger();
    AppLogger.init([logger]);
  });

  group('ConnectivityInterceptor', () {
    test('rejects without hitting the network when offline', () async {
      final setup = _build(
        auth: null,
        backend: _acceptsValidToken,
        online: false,
      );
      await expectLater(
        setup.api.getApiService(url: '/a'),
        throwsA(isA<FetchDataException>()),
      );
      expect(setup.adapter.requests, isEmpty);
    });
  });

  group('AuthTokenInterceptor', () {
    test('adds the raw token', () async {
      final setup = _build(
        auth: FakeAuthService(token: 'valid'),
        backend: _acceptsValidToken,
      );
      expect(await setup.api.getApiService(url: '/a'), {'ok': true});
      expect(setup.adapter.requests.single.headers['Authorization'], 'valid');
    });

    test('sends no header without an auth service', () async {
      final setup = _build(auth: null, backend: (_) => (status: 200, body: {}));
      await setup.api.getApiService(url: '/a');
      expect(
        setup.adapter.requests.single.headers.containsKey('Authorization'),
        isFalse,
      );
    });
  });

  group('UnauthorizedInterceptor', () {
    test('refreshes the token and retries once', () async {
      final auth = FakeAuthService(token: 'old', refreshedToken: 'valid');
      final setup = _build(auth: auth, backend: _acceptsValidToken);

      expect(await setup.api.getApiService(url: '/a'), {'ok': true});
      expect(auth.refreshCalls, 1);
      expect(auth.clearSessionCalls, 0);
      expect(setup.adapter.sentHeaders.map((h) => h['Authorization']), [
        'old',
        'valid',
      ]);
    });

    test('parallel 401s share a single refresh', () async {
      final auth = FakeAuthService(token: 'old', refreshedToken: 'valid');
      final setup = _build(auth: auth, backend: _acceptsValidToken);

      final results = await Future.wait([
        for (var i = 0; i < 3; i++) setup.api.getApiService(url: '/a$i'),
      ]);
      expect(results, everyElement({'ok': true}));
      expect(auth.refreshCalls, 1);
    });

    test('signs out once, silently to callers, when refresh fails', () async {
      final auth = FakeAuthService(token: 'old');
      final events = <String>[];
      final setup = _build(
        auth: auth,
        backend: _acceptsValidToken,
        events: events,
      );

      await Future.wait([
        for (var i = 0; i < 2; i++)
          expectLater(
            setup.api.getApiService(url: '/a$i'),
            throwsA(isA<RequestCancelledException>()),
          ),
      ]);
      expect(auth.clearSessionCalls, 1);
      expect(setup.expiredMessages, ['Token expired']);
      // Realtime stops before the session is cleared.
      expect(events, ['ending:0', 'expired:1']);
    });

    test(
      'cancels authenticated requests in flight when the session ends',
      () async {
        final auth = FakeAuthService(token: 'old');
        final setup = _build(
          auth: auth,
          backend: (o) => o.path == '/slow'
              ? (status: 200, body: {'ok': true})
              : _acceptsValidToken(o),
        );
        setup.adapter.delayFor = (o) => o.path == '/slow';

        final slow = setup.api.getApiService(url: '/slow');
        await expectLater(
          setup.api.getApiService(url: '/a'),
          throwsA(isA<RequestCancelledException>()),
        );
        await expectLater(slow, throwsA(isA<RequestCancelledException>()));
      },
    );

    test('does not loop when the retried request is 401 again', () async {
      final auth = FakeAuthService(token: 'old', refreshedToken: 'still-bad');
      final setup = _build(auth: auth, backend: _acceptsValidToken);

      await expectLater(
        setup.api.getApiService(url: '/a'),
        throwsA(isA<RequestCancelledException>()),
      );
      expect(setup.adapter.requests, hasLength(2));
      expect(auth.clearSessionCalls, 1);
    });

    test(
      'ignores 401 on unauthenticated requests (e.g. wrong login password)',
      () async {
        final auth = FakeAuthService();
        final setup = _build(auth: auth, backend: _acceptsValidToken);

        await expectLater(
          setup.api.postApiService(url: '/login'),
          throwsA(isA<UnAuthorizedException>()),
        );
        expect(auth.refreshCalls, 0);
        expect(auth.clearSessionCalls, 0);
      },
    );
  });

  group('LoggingInterceptor', () {
    test('logs through AppLogger and masks secrets', () async {
      final setup = _build(
        auth: FakeAuthService(token: 'jwt-secret-9'),
        backend: (_) => (status: 200, body: {'ok': true}),
      );
      await setup.api.postApiService(
        url: '/a',
        body: {
          'email': 'a@b.co',
          'password': 'Secret#1',
          'nested': {'refreshToken': 'rt-123'},
        },
      );

      final text = logger.allText;
      expect(logger.entries.every((e) => e.tag == 'HTTP'), isTrue);
      expect(text, contains('a@b.co'));
      expect(text, isNot(contains('Secret#1')));
      expect(text, isNot(contains('rt-123')));
      expect(text, isNot(contains('jwt-secret-9')));
    });
  });
}
