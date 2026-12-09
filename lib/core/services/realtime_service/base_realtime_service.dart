import '../../enums/realtime_qos.dart';
import 'realtime_message.dart';
import 'realtime_topics.dart';

/// Realtime (MQTT) transport, one connection shared by the whole app.
/// Features depend on this contract only; `MqttRealtimeService` is the one
/// file that knows the MQTT package, so tests swap in a fake.
abstract class BaseRealtimeService {
  /// False when the broker isn't configured: nothing connects, publishes
  /// return false and features stay on REST.
  bool get isEnabled;

  bool get isConnected;

  /// Connection changes, de-duplicated (never `false, false`).
  Stream<bool> get connectionChanges;

  RealtimeTopics get topics;

  /// Opens the connection for the signed-in user. Idempotent; concurrent
  /// calls share one attempt. A failure retries with backoff until
  /// [disconnect].
  Future<void> connect();

  /// Drops the socket and connects again with the backoff reset (back from
  /// the background, network switched).
  Future<void> reconnect();

  /// Retries now if a session wants the connection and it's down (the
  /// network came back).
  void retryNow();

  /// Graceful close; stops retrying (logout).
  Future<void> disconnect();

  /// Listens to [topic] until [unsubscribe]; kept across reconnects.
  /// Counted, so two listeners of one topic need two unsubscribes.
  void subscribe(String topic, {RealtimeQos qos = RealtimeQos.atLeastOnce});

  void unsubscribe(String topic);

  /// Frames received on [topic].
  Stream<RealtimeMessage> messages(String topic);

  /// Publishes [payload] as JSON. False (never a throw) when not connected
  /// or the publish failed, so the caller can fall back or mark it failed.
  bool publish(
    String topic,
    Map<String, dynamic> payload, {
    RealtimeQos qos = RealtimeQos.atMostOnce,
    bool retain = false,
  });

  /// Publishes an empty retained message, so the broker drops the retained
  /// state of [topic] (e.g. the driver's location on sign-out). False when
  /// not connected or it failed.
  bool clearRetained(String topic);
}
