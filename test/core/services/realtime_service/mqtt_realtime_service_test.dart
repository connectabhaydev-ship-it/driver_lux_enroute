import 'dart:convert';

import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/services/realtime_service/realtime_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_auth_service.dart';

void main() {
  test('backoff doubles from 1 s, caps at 30 s, jitter ±20 %', () {
    expect(MqttRealtimeService.retryDelay(0, 0.5), const Duration(seconds: 1));
    expect(MqttRealtimeService.retryDelay(2, 0.5), const Duration(seconds: 4));
    expect(
      MqttRealtimeService.retryDelay(9, 0.5),
      RealtimeConstants.maxRetryDelay,
    );
    expect(MqttRealtimeService.retryDelay(9, 0), const Duration(seconds: 24));
    expect(MqttRealtimeService.retryDelay(9, 1), const Duration(seconds: 36));
  });

  test('payload: JSON object, empty → null, anything else throws', () {
    List<int> bytes(String s) => utf8.encode(s);
    expect(MqttRealtimeService.decodePayload(bytes('{"a":1}')), {'a': 1});
    expect(MqttRealtimeService.decodePayload(bytes('  ')), isNull);
    expect(
      () => MqttRealtimeService.decodePayload(bytes('[1]')),
      throwsFormatException,
    );
    expect(
      () => MqttRealtimeService.decodePayload(bytes('nope')),
      throwsFormatException,
    );
  });

  test('topics: sorted conversation id, env prefix', () {
    expect(RealtimeTopics.conversationId('b2', 'a1'), 'a1.b2');
    const topics = RealtimeTopics('dev');
    expect(topics.chat('a1.b2'), 'lux/dev/connection/chat/a1.b2');
    expect(topics.chatStatus, 'lux/dev/status/chat');
    expect(topics.driverLocation('d1'), 'lux/dev/driverLocation/d1');
  });

  test('without a broker it never connects and never publishes', () async {
    final service = MqttRealtimeService(
      const RealtimeConfig(host: '', port: 1883, topicEnv: ''),
      FakeAuthService(token: 't', userId: 'me'),
    );
    expect(service.isEnabled, isFalse);
    await service.connect();
    expect(service.isConnected, isFalse);
    expect(service.publish('lux/dev/status/chat', {'a': 1}), isFalse);
  });

  test(
    'a frame maps back to its subscribed topic when . and / are swapped',
    () {
      const chat = 'lux/dev/connection/chat/a1.b2';
      const subscribed = [chat, 'lux/dev/status/chat'];
      expect(MqttRealtimeService.subscribedTopic(chat, subscribed), chat);
      expect(
        MqttRealtimeService.subscribedTopic(
          'lux/dev/connection/chat/a1/b2',
          subscribed,
        ),
        chat,
      );
      expect(
        MqttRealtimeService.subscribedTopic('lux/dev/other', subscribed),
        'lux/dev/other',
      );
    },
  );
}
