import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:driver_lux_enroute/core/services/alert_service/base_alert_service.dart';
import 'package:driver_lux_enroute/core/services/internet_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeConnectivity implements Connectivity {
  _FakeConnectivity(this.changes);

  final StreamController<List<ConnectivityResult>> changes;

  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.wifi,
  ];

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _NoAlerts implements BaseAlertService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  test(
    'a Wi-Fi → mobile switch is reported; the same network is not',
    () async {
      final changes = StreamController<List<ConnectivityResult>>.broadcast();
      final connectivity = _FakeConnectivity(changes);
      final service = await InternetService(
        _NoAlerts(),
        reachabilityUrl: '',
        connectivity: connectivity,
      ).init();
      var switches = 0;
      final sub = service.onNetworkChanged.listen((_) => switches++);

      changes
        ..add([ConnectivityResult.mobile])
        ..add([ConnectivityResult.mobile]);
      await pumpEventQueue();

      expect(switches, 1);
      expect(service.isConnected, isTrue);
      await sub.cancel();
      await service.dispose();
      await changes.close();
    },
  );
}
