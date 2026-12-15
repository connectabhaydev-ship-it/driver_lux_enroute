import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/constants/realtime_constants.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/dio/api_service.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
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
    expect(payload, {
      'driverId': 'd1',
      'currentLocation': {'lat': 40.75, 'lng': -73.98},
      'heading': 87.5,
      'speed': 12.4,
      'accuracy': 8.0,
      'recordedAt': FakeLocationService.recordedAt.millisecondsSinceEpoch,
      'bookingId': '',
      'isMock': false,
      'appState': 'foreground',
    });
  });

  test('sends the active booking and the app state', () async {
    await publisher.start();
    await pumpEventQueue();
    publisher
      ..appState = AppVisibility.background
      ..bookingId = 'b1';

    final payload = realtime.published.last.payload;
    expect(payload['bookingId'], 'b1');
    expect(payload['appState'], 'background');
  });

  // testWidgets runs on a fake clock: pump moves the timers on.
  testWidgets('a ride shares every 4 s, idle every 20 s, re-reading a stale '
      'fix', (tester) async {
    await publisher.start();
    await tester.pump();
    // The fake's stream ends after one fix: don't follow it again.
    location.accessNow = PermissionAccess.askable;
    final first = realtime.published.length;

    await tester.pump(RealtimeConstants.locationTripInterval);
    expect(realtime.published.length, first, reason: 'idle: not yet');
    await tester.pump(RealtimeConstants.locationIdleInterval);
    expect(realtime.published.length, first + 1);
    expect(location.reads, 1, reason: 'the fix was stale');

    publisher.bookingId = 'b1'; // sends at once, then at the ride pace
    await tester.pump(RealtimeConstants.locationTripInterval);
    await tester.pump(RealtimeConstants.locationTripInterval);
    expect(realtime.published.length, first + 4);
    await publisher.stop();
  });

  test('stop unlinks the booking', () async {
    await publisher.start();
    publisher.bookingId = 'b1';
    await publisher.stop();
    expect(publisher.bookingId, isEmpty);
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
        'heading': 87.5,
        'speed': 12.4,
        'accuracy': 8.0,
        'recordedAt': FakeLocationService.recordedAt.millisecondsSinceEpoch,
        'bookingId': '',
        'isMock': false,
        'appState': 'foreground',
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

  test(
    'start and resume ask for nothing; it follows once location is on',
    () async {
      location
        ..point = null
        ..accessNow = PermissionAccess.askable;
      await publisher.start();
      await pumpEventQueue();
      await publisher.resume();
      expect(location.permissionRequests, 0);

      location
        ..point = FakeLocationService.here
        ..accessNow = PermissionAccess.granted;
      await publisher.resume();
      await pumpEventQueue();
      expect(realtime.published, isNotEmpty);
    },
  );

  test('a 0,0 reading is never published', () async {
    final invalid = DriverLocationPublisher(
      realtime,
      FakeLocationService(point: const GeoPoint(0, 0)),
      FakeAuthService(userId: 'd1'),
      api,
    );
    await invalid.start();
    await pumpEventQueue();
    expect(realtime.published, isEmpty);
    expect(api.puts, isEmpty);
    await invalid.stop();
  });
}
