import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:meta/meta.dart';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

import '../../constants/realtime_constants.dart';
import '../../enums/realtime_qos.dart';
import '../auth_service/base_auth_service.dart';
import '../logger_service/app_logger.dart';
import 'base_realtime_service.dart';
import 'realtime_config.dart';
import 'realtime_message.dart';
import 'realtime_topics.dart';

/// [BaseRealtimeService] over MQTT 3.1.1 (`mqtt_client`): the only file that
/// imports the MQTT package.
///
/// - A fresh client per attempt; late callbacks from a replaced client are
///   ignored (`identical(_client, client)`).
/// - Every client runs in a guarded zone: socket errors the package leaves
///   unhandled (a write to a dead socket fails `Socket.done`) are logged and
///   handled as a lost connection, never reaching the app's zone handler.
/// - The app owns reconnection (the package's auto-reconnect is off): 1 s,
///   2 s, 4 s … 30 s ±20 %, retrying until [disconnect]. An auth rejection
///   waits the full 30 s.
/// - Subscribed topics are kept and re-subscribed on every connect; frames
///   published while offline are not replayed (callers re-read over REST).
/// - Logs topics and states only, never payloads (chat text) or the login.
/// Builds the MQTT client (host, client id, port); swapped in tests.
typedef MqttClientFactory = MqttServerClient Function(
  String host,
  String clientId,
  int port,
);

class MqttRealtimeService implements BaseRealtimeService {
  MqttRealtimeService(
    this._config,
    this._auth, {
    Random? random,
    @visibleForTesting MqttClientFactory? clientFactory,
  }) : _random = random ?? Random(),
       _clientFactory = clientFactory ?? MqttServerClient.withPort;

  static const String _tag = 'MQTT';

  final RealtimeConfig _config;
  final BaseAuthService _auth;
  final Random _random;
  final MqttClientFactory _clientFactory;

  /// Catches async socket errors of the clients created inside it.
  late final Zone _guard = Zone.current.fork(
    specification: ZoneSpecification(
      handleUncaughtError: (_, _, _, error, stack) =>
          _onSocketError(error, stack),
    ),
  );

  final StreamController<bool> _connection = StreamController.broadcast();
  final StreamController<RealtimeMessage> _messages =
      StreamController.broadcast();

  /// Subscribed topics → listener count and QoS.
  final Map<String, int> _listeners = {};
  final Map<String, RealtimeQos> _topicQos = {};

  MqttServerClient? _client;
  StreamSubscription<List<MqttReceivedMessage<MqttMessage>>>? _updates;
  Future<void>? _connecting;
  Timer? _retryTimer;
  int _attempt = 0;

  /// A session wants the connection: cleared by [disconnect] so a pending
  /// attempt or retry stops.
  bool _wanted = false;
  bool? _lastEmitted;
  bool _loggedDisabled = false;

  @override
  bool get isEnabled => _config.isEnabled;

  @override
  bool get isConnected =>
      _client?.connectionStatus?.state == MqttConnectionState.connected;

  /// A retry is waiting on its backoff timer.
  @visibleForTesting
  bool get isRetryScheduled => _retryTimer?.isActive ?? false;

  @override
  Stream<bool> get connectionChanges => _connection.stream;

  @override
  RealtimeTopics get topics => RealtimeTopics(_config.topicEnv);

  @override
  Future<void> connect() {
    if (!_config.isEnabled) {
      if (!_loggedDisabled) {
        _loggedDisabled = true;
        AppLogger.info('Broker not configured: realtime off', tag: _tag);
      }
      return Future.value();
    }
    _wanted = true;
    if (isConnected) return Future.value();
    return _connecting ??= _connectGuarded().whenComplete(
      () => _connecting = null,
    );
  }

  @override
  Future<void> reconnect() {
    if (_connecting case final pending?) return pending;
    AppLogger.info('Reconnect requested', tag: _tag);
    _attempt = 0;
    _release();
    _emit(false);
    return connect();
  }

  @override
  void retryNow() {
    if (!_wanted || isConnected) return;
    AppLogger.debug('Network back: retrying now', tag: _tag);
    _retryTimer?.cancel();
    _retryTimer = null;
    _attempt = 0;
    unawaited(connect());
  }

  @override
  Future<void> disconnect() async {
    if (_wanted || _client != null) {
      AppLogger.info('Disconnect requested', tag: _tag);
    }
    _wanted = false;
    _retryTimer?.cancel();
    _retryTimer = null;
    _attempt = 0;
    _release();
    _emit(false);
  }

  @override
  void subscribe(String topic, {RealtimeQos qos = RealtimeQos.atLeastOnce}) {
    final count = (_listeners[topic] ?? 0) + 1;
    _listeners[topic] = count;
    _topicQos[topic] = qos;
    AppLogger.debug(
      'Subscribe $topic (${qos.name}, listeners $count'
      '${isConnected ? '' : ', pending connect'})',
      tag: _tag,
    );
    if (count == 1 && isConnected) _client?.subscribe(topic, _mqttQos(qos));
  }

  @override
  void unsubscribe(String topic) {
    final count = (_listeners[topic] ?? 0) - 1;
    if (count > 0) {
      _listeners[topic] = count;
      AppLogger.debug('Unsubscribe $topic (listeners $count)', tag: _tag);
      return;
    }
    AppLogger.debug('Unsubscribe $topic (last listener)', tag: _tag);
    _listeners.remove(topic);
    _topicQos.remove(topic);
    if (isConnected) _client?.unsubscribe(topic);
  }

  @override
  Stream<RealtimeMessage> messages(String topic) =>
      _messages.stream.where((m) => m.topic == topic);

  @override
  bool publish(
    String topic,
    Map<String, dynamic> payload, {
    RealtimeQos qos = RealtimeQos.atMostOnce,
    bool retain = false,
  }) => _send(
    topic,
    MqttClientPayloadBuilder()..addUTF8String(jsonEncode(payload)),
    qos: qos,
    retain: retain,
  );

  @override
  bool clearRetained(String topic) => _send(
    topic,
    MqttClientPayloadBuilder(),
    qos: RealtimeQos.atLeastOnce,
    retain: true,
  );

  bool _send(
    String topic,
    MqttClientPayloadBuilder builder, {
    required RealtimeQos qos,
    required bool retain,
  }) {
    final client = _client;
    if (client == null || !isConnected) {
      AppLogger.debug('↑ $topic skipped: offline', tag: _tag);
      return false;
    }
    try {
      client.publishMessage(
        topic,
        _mqttQos(qos),
        builder.payload!,
        retain: retain,
      );
      AppLogger.debug('↑ $topic${retain ? ' (retained)' : ''}', tag: _tag);
      return true;
    } on Object catch (e, s) {
      AppLogger.warning(
        'Publish failed: $topic',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      return false;
    }
  }

  /// Runs [_connect] in [_guard] (the socket is created there, so its late
  /// errors land in [_onSocketError]). The result is handed back through a
  /// completer of the caller's zone: a future can't cross error zones.
  Future<void> _connectGuarded() {
    final done = Completer<void>();
    _guard.run(
      () => _connect().then(
        (_) => done.complete(),
        onError: (Object e, StackTrace s) {
          _onSocketError(e, s);
          done.complete();
        },
      ),
    );
    return done.future;
  }

  /// A socket error nobody awaited (connection abort, no route to host …):
  /// log it and treat it as a lost connection. Never rethrown.
  void _onSocketError(Object error, StackTrace stack) {
    AppLogger.warning(
      'Socket error',
      tag: _tag,
      error: error,
      stackTrace: stack,
    );
    // A pending attempt reports its own failure; a live client is still fine.
    if (_connecting != null || isConnected || !_wanted) return;
    _release();
    _emit(false);
    _scheduleRetry();
  }

  Future<void> _connect() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    final userId = _auth.userId;
    // Signed out (or a logout raced this attempt): nothing to retry.
    if (userId == null || userId.isEmpty || !_wanted) {
      AppLogger.debug('Connect skipped: signed out', tag: _tag);
      return;
    }

    _release();
    final clientId =
        '${RealtimeConstants.clientIdPrefix}-$userId-'
        '${DateTime.now().millisecondsSinceEpoch}';
    final client = _clientFactory(_config.host, clientId, _config.port)
      ..secure = _config.useTls
      ..keepAlivePeriod = RealtimeConstants.keepAlive.inSeconds
      ..disconnectOnNoResponsePeriod =
          RealtimeConstants.noResponseTimeout.inSeconds
      ..autoReconnect = false
      ..connectionMessage = MqttConnectMessage()
          .withClientIdentifier(clientId)
          .startClean();
    client
      ..setProtocolV311()
      ..logging(on: false)
      ..onConnected = (() => _onConnected(client))
      ..onDisconnected = (() => _onDisconnected(client))
      ..onSubscribed = ((topic) =>
          AppLogger.debug('Subscribed: $topic', tag: _tag))
      ..onUnsubscribed = ((topic) =>
          AppLogger.debug('Unsubscribed: $topic', tag: _tag))
      ..onSubscribeFail = (topic) =>
          AppLogger.warning('Subscribe failed: $topic', tag: _tag);
    _client = client;

    AppLogger.info(
      'Connecting to ${_config.host}:${_config.port} '
      '(attempt ${_attempt + 1})',
      tag: _tag,
    );
    try {
      await client.connect(
        _config.username.isEmpty ? null : _config.username,
        _config.password.isEmpty ? null : _config.password,
      );
      if (!identical(_client, client)) return;
      if (!isConnected) {
        throw StateError('CONNACK ${client.connectionStatus?.returnCode}');
      }
    } on Object catch (e, s) {
      // A newer attempt (or a logout) owns the socket now.
      if (!identical(_client, client)) return;
      final code = client.connectionStatus?.returnCode;
      _release();
      _emit(false);
      AppLogger.warning(
        'Connect failed (code $code, attempt ${_attempt + 1})',
        tag: _tag,
        error: e,
        stackTrace: s,
      );
      _scheduleRetry(
        authFailed:
            code == MqttConnectReturnCode.notAuthorized ||
            code == MqttConnectReturnCode.badUsernameOrPassword,
      );
    }
  }

  void _onConnected(MqttServerClient client) {
    if (!identical(_client, client)) return;
    _attempt = 0;
    unawaited(_updates?.cancel());
    _updates = client.updates?.listen(
      _onFrames,
      onError: (Object e, StackTrace s) => AppLogger.warning(
        'Updates stream error',
        tag: _tag,
        error: e,
        stackTrace: s,
      ),
    );
    for (final entry in _topicQos.entries) {
      client.subscribe(entry.key, _mqttQos(entry.value));
    }
    AppLogger.info(
      'Connected; ${_topicQos.length} topic(s) subscribed',
      tag: _tag,
    );
    _emit(true);
  }

  void _onDisconnected(MqttServerClient client) {
    if (!identical(_client, client)) return;
    final solicited =
        client.connectionStatus?.disconnectionOrigin ==
        MqttDisconnectionOrigin.solicited;
    _emit(false);
    if (solicited) {
      AppLogger.info('Disconnected', tag: _tag);
      return;
    }
    AppLogger.warning(
      'Connection lost (code ${client.connectionStatus?.returnCode})',
      tag: _tag,
    );
    _release();
    _scheduleRetry();
  }

  void _onFrames(List<MqttReceivedMessage<MqttMessage>> frames) {
    for (final frame in frames) {
      final message = frame.payload;
      if (message is! MqttPublishMessage) continue;
      final Map<String, dynamic>? payload;
      try {
        payload = decodePayload(message.payload.message.toList());
      } on FormatException catch (e) {
        AppLogger.warning(
          '↓ ${frame.topic} dropped: invalid payload',
          tag: _tag,
          error: e,
        );
        continue;
      }
      AppLogger.debug('↓ ${frame.topic}', tag: _tag);
      _messages.add(
        RealtimeMessage(
          topic: subscribedTopic(frame.topic, _listeners.keys),
          payload: payload,
          retained: message.header?.retain ?? false,
          receivedAt: DateTime.now(),
        ),
      );
    }
  }

  void _scheduleRetry({bool authFailed = false}) {
    if (!_wanted || (_retryTimer?.isActive ?? false)) return;
    final delay = authFailed
        ? RealtimeConstants.maxRetryDelay
        : retryDelay(_attempt, _random.nextDouble());
    _attempt = min(_attempt + 1, RealtimeConstants.maxRetryAttempt);
    AppLogger.debug(
      'Retry in ${delay.inMilliseconds} ms'
      '${authFailed ? ' (auth rejected)' : ''}',
      tag: _tag,
    );
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      unawaited(connect());
    });
  }

  /// Drops the current client without a retry (its callbacks are detached
  /// first, so it can't schedule one).
  void _release() {
    final client = _client;
    _client = null;
    unawaited(_updates?.cancel());
    _updates = null;
    if (client == null) return;
    client
      ..onConnected = null
      ..onDisconnected = null
      ..onSubscribed = null
      ..onUnsubscribed = null
      ..onSubscribeFail = null;
    try {
      client.disconnect();
    } on Object catch (e) {
      AppLogger.debug('Release: $e', tag: _tag);
    }
  }

  void _emit(bool connected) {
    if (_lastEmitted == connected) return;
    _lastEmitted = connected;
    AppLogger.debug(connected ? 'State: online' : 'State: offline', tag: _tag);
    _connection.add(connected);
  }

  static MqttQos _mqttQos(RealtimeQos qos) => switch (qos) {
    RealtimeQos.atMostOnce => MqttQos.atMostOnce,
    RealtimeQos.atLeastOnce => MqttQos.atLeastOnce,
  };

  /// The backoff before retry [attempt] (0-based): `1 s × 2^attempt`, capped
  /// at 30 s, scaled by 0.8–1.2 from [jitter] (0–1).
  @visibleForTesting
  static Duration retryDelay(int attempt, double jitter) {
    final base = RealtimeConstants.baseRetryDelay * pow(2, attempt);
    final capped = base > RealtimeConstants.maxRetryDelay
        ? RealtimeConstants.maxRetryDelay
        : base;
    const spread = RealtimeConstants.retryJitter;
    return capped * (1 - spread + jitter.clamp(0, 1) * spread * 2);
  }

  /// The subscribed topic a frame belongs to. RabbitMQ's MQTT plugin swaps
  /// `.` and `/` (AMQP routing keys), so a frame published on `…/a.b` comes
  /// back as `…/a/b`: match with the two treated alike. Unknown → as received.
  @visibleForTesting
  static String subscribedTopic(String received, Iterable<String> subscribed) {
    String normalize(String t) => t.replaceAll('.', '/');
    final key = normalize(received);
    for (final topic in subscribed) {
      if (topic == received) return topic;
    }
    for (final topic in subscribed) {
      if (normalize(topic) == key) return topic;
    }
    return received;
  }

  /// UTF-8 JSON object → map; empty or blank → null (a cleared retained
  /// topic). Anything else throws [FormatException].
  @visibleForTesting
  static Map<String, dynamic>? decodePayload(List<int> bytes) {
    final text = utf8.decode(bytes, allowMalformed: true).trim();
    if (text.isEmpty) return null;
    final json = jsonDecode(text);
    if (json is Map<String, dynamic>) return json;
    throw const FormatException('Payload is not a JSON object');
  }
}
