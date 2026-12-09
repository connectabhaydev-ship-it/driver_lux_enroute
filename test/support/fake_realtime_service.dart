import 'dart:async';

import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/services/realtime_service/realtime_service.dart';

/// In-memory [BaseRealtimeService]: records subscriptions and publishes,
/// [emit] delivers a frame, [setConnected] flips the connection.
class FakeRealtimeService implements BaseRealtimeService {
  FakeRealtimeService({this.connected = true, this.publishSucceeds = true});

  bool connected;
  bool publishSucceeds;
  final Map<String, int> subscriptions = {};
  final List<({String topic, Map<String, dynamic> payload})> published = [];
  final List<String> cleared = [];
  final _frames = StreamController<RealtimeMessage>.broadcast();
  final _connection = StreamController<bool>.broadcast();

  void emit(String topic, Map<String, dynamic>? payload) => _frames.add(
    RealtimeMessage(topic: topic, payload: payload, receivedAt: DateTime(2026)),
  );

  void setConnected(bool value) {
    connected = value;
    _connection.add(value);
  }

  @override
  bool get isEnabled => true;

  @override
  bool get isConnected => connected;

  @override
  Stream<bool> get connectionChanges => _connection.stream;

  @override
  RealtimeTopics get topics => const RealtimeTopics('test');

  @override
  Future<void> connect() async {}

  @override
  Future<void> reconnect() async {}

  @override
  void retryNow() {}

  @override
  Future<void> disconnect() async {}

  @override
  void subscribe(String topic, {RealtimeQos qos = RealtimeQos.atLeastOnce}) =>
      subscriptions[topic] = (subscriptions[topic] ?? 0) + 1;

  @override
  void unsubscribe(String topic) {
    final count = (subscriptions[topic] ?? 0) - 1;
    if (count > 0) {
      subscriptions[topic] = count;
    } else {
      subscriptions.remove(topic);
    }
  }

  @override
  Stream<RealtimeMessage> messages(String topic) =>
      _frames.stream.where((m) => m.topic == topic);

  @override
  bool publish(
    String topic,
    Map<String, dynamic> payload, {
    RealtimeQos qos = RealtimeQos.atMostOnce,
    bool retain = false,
  }) {
    if (!connected || !publishSucceeds) return false;
    published.add((topic: topic, payload: payload));
    return true;
  }

  @override
  bool clearRetained(String topic) {
    if (!connected) return false;
    cleared.add(topic);
    return true;
  }
}
