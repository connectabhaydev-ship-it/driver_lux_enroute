import 'package:driver_lux_enroute/core/services/services.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/recording_logger.dart';

void main() {
  late RecordingLogger logger;

  setUp(() {
    logger = RecordingLogger();
    AppLogger.init([logger]);
  });

  tearDown(getIt.reset);

  test('logStatus reports ready, lazy and missing services without creating lazies', () {
    var alertCreated = false;
    getIt
      ..registerSingleton<BaseNavigationService>(NavigationService())
      ..registerLazySingleton<BaseAlertService>(() {
        alertCreated = true;
        return ToastAlertService();
      });

    ServiceLocator().logStatus(startupTime: const Duration(milliseconds: 420));

    final report = logger.entries.single;
    expect(report.tag, 'Startup');
    expect(report.message, contains('Services ready in 420 ms'));
    expect(report.message, contains('✓ Navigation: NavigationService'));
    expect(
      report.message,
      contains('○ Alerts: registered, created on first use'),
    );
    expect(report.message, contains('– Auth: not registered'));
    expect(alertCreated, isFalse);
  });
}
