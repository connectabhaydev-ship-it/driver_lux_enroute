import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/network/dio/api_service.dart';
import 'package:driver_lux_enroute/core/services/realtime_service/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_service.dart';
import '../../../support/fake_map_services.dart';
import '../../../support/fake_realtime_service.dart';

/// Records `PUT` bodies (the REST fallback).
class _RecordingApi implements ApiService {
  final List<Object?> puts = [];

  @override
  Future<dynamic> putApiService({
    required String url,
    required Object? body,
    Map<String, dynamic>? headers,
    CancelToken? cancelToken,
  }) async {
    puts.add(body);
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const topic = 'lux/test/driverLocation/d1';

  late FakeRealtimeService realtime;
  late FakeLocationService location;
  late _RecordingApi api;
  late DriverLocationPublisher publisher;

  setUp(() {
    realtime = FakeRealtimeService();
    location = FakeLocationService();
    api = _RecordingApi();
    publisher = DriverLocationPublisher(
      realtime,
      location,
      FakeAuthService(userId: 'd1'),
      api,
    );
  });

  tearDown(() => publisher.stop());

  test('publishes the first fix retained, with background mode on', () async {
    await publisher.start();
    await pumpEventQueue();

    expect(location.backgroundMode, isTrue);
    expect(realtime.published.single.topic, topic);
    final payload = realtime.published.single.payload;
    expect(payload['driverId'], 'd1');
    expect(payload['currentLocation'], {'lat': 40.75, 'lng': -73.98});
    expect(payload['sentAt'], isA<int>());
  });

  test('a failed publish falls back to REST, at most once a minute', () async {
    realtime.connected = false;
    await publisher.start();
    await pumpEventQueue();
    await publisher.resume(); // the stream ended: follows again, one more fix
    await pumpEventQueue();

    expect(api.puts, [
      {
        'currentLocation': {'lat': 40.75, 'lng': -73.98},
      },
    ]);
  });

  test('stop clears the retained location and background mode', () async {
    await publisher.start();
    await publisher.stop();

    expect(realtime.cleared, [topic]);
    expect(location.backgroundMode, isFalse);
    expect(publisher.isRunning, isFalse);
  });

  test('signed out or permission refused: nothing is shared', () async {
    final noUser = DriverLocationPublisher(
      realtime,
      location,
      FakeAuthService(),
      api,
    );
    await noUser.start();
    expect(noUser.isRunning, isFalse);

    final refused = DriverLocationPublisher(
      realtime,
      FakeLocationService(point: null),
      FakeAuthService(userId: 'd1'),
      api,
    );
    await refused.start();
    await pumpEventQueue();
    expect(realtime.published, isEmpty);
    await refused.stop();
  });
}
