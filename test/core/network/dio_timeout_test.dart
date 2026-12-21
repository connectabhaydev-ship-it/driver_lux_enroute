import 'dart:io';

import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/config/env/env.dart';
import 'package:driver_lux_enroute/core/localization/app_l10n.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_env_values.dart';

/// Real socket, real IO adapter: a server that accepts but never answers
/// must end in a timeout error, not hang.
void main() {
  late HttpServer server;

  setUpAll(() async {
    EnvironmentConfig.initialize(
      environment: AppEnvironment.development,
      values: const FakeEnvValues(),
    );
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((_) {}); // never responds
  });

  tearDownAll(() => server.close(force: true));

  test('a silent server fails with the timeout error', () async {
    final dio = Dio();
    final service = DioApiService(dio: dio);
    dio.options.receiveTimeout = const Duration(milliseconds: 300);
    final url = 'http://${server.address.host}:${server.port}/slow';

    await expectLater(
      service.getApiService(url: url),
      throwsA(
        isA<FetchDataException>().having(
          (e) => '$e',
          'message',
          appL10n.kErrorTimeout,
        ),
      ),
    );
  }, timeout: const Timeout(Duration(seconds: 5)));
}
