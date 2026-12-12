import 'dart:async';
import 'dart:io';

import 'package:driver_lux_enroute/core/services/realtime_service/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../../../support/fake_auth_service.dart';

const _socketError = SocketException(
  'Software caused connection abort',
  osError: OSError('Software caused connection abort', 103),
);

/// A client that never opens a socket: [connect] fails, or succeeds and then
/// leaves a socket error unhandled, like a keep-alive write to a dead socket.
class _FakeClient extends MqttServerClient {
  _FakeClient(super.host, super.id, super.port, {required this.failConnect})
    : super.withPort();

  final bool failConnect;
  final _status = MqttClientConnectionStatus();

  @override
  MqttClientConnectionStatus? get connectionStatus => _status;

  @override
  Stream<List<MqttReceivedMessage<MqttMessage>>>? get updates =>
      Stream.error(_socketError);

  @override
  Future<MqttClientConnectionStatus?> connect([String? u, String? p]) async {
    if (failConnect) throw _socketError;
    _status.state = MqttConnectionState.connected;
    onConnected?.call();
    // Unawaited, as the package's socket.done is: only a zone can catch it.
    unawaited(
      Future<void>.delayed(Duration.zero, () {
        _status
          ..state = MqttConnectionState.disconnected
          ..disconnectionOrigin = MqttDisconnectionOrigin.unsolicited;
        throw _socketError;
      }),
    );
    return _status;
  }

  @override
  void disconnect() => _status.state = MqttConnectionState.disconnected;

  @override
  Subscription? subscribe(String topic, MqttQos qosLevel) => null;
}

Future<List<Object>> _uncaught(Future<void> Function() body) async {
  final errors = <Object>[];
  final done = Completer<void>();
  unawaited(
    runZonedGuarded(
      () => body().then((_) => done.complete()),
      (e, _) => errors.add(e),
    ),
  );
  await done.future;
  await pumpEventQueue();
  return errors;
}

MqttRealtimeService _service({required bool failConnect}) =>
    MqttRealtimeService(
      const RealtimeConfig(host: 'broker', port: 1883, topicEnv: 'dev'),
      FakeAuthService(token: 't', userId: 'me'),
      clientFactory: (h, id, port) =>
          _FakeClient(h, id, port, failConnect: failConnect),
    );

void main() {
  test('a socket error on connect is caught and a retry scheduled', () async {
    final service = _service(failConnect: true);
    final errors = await _uncaught(service.connect);
    expect(errors, isEmpty);
    expect(service.isConnected, isFalse);
    expect(service.isRetryScheduled, isTrue);
    await service.disconnect();
  });

  test('a socket error on the live connection is caught and a retry '
      'scheduled', () async {
    final service = _service(failConnect: false);
    final errors = await _uncaught(service.connect);
    expect(errors, isEmpty);
    expect(service.isConnected, isFalse);
    expect(service.isRetryScheduled, isTrue);
    await service.disconnect();
  });
}
