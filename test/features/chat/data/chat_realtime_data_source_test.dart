import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/chat/data/data_sources/realtime/chat_realtime_data_source.dart';
import 'package:driver_lux_enroute/features/chat/data/models/chat_message_model.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_realtime_service.dart';

void main() {
  const topic = 'lux/test/connection/chat/a1.b2';

  test('subscribes while listened to and parses frames', () async {
    final realtime = FakeRealtimeService();
    final source = ChatRealtimeDataSourceImpl(realtime);
    final events = <ChatEvent>[];
    final sub = source.events(myId: 'b2', peerId: 'a1').listen(events.add);
    expect(realtime.subscriptions, {topic: 1});

    realtime
      ..emit(topic, {
        'eventType': 'chat',
        'senderId': 'a1',
        'receiverId': 'b2',
        'message': 'Hi',
        'type': 'text',
        'userType': 'user',
        'messageId': 'm1',
        'sentAt': 1765270800,
        'additionalData': <Object>[],
      })
      ..emit(topic, {'eventType': 'unknown'})
      ..emit(topic, null)
      ..emit(topic, {
        'eventType': 'delivered',
        'receiverId': 'a1',
        'messageId': 'm0',
        'deliveredAt': 1765270801,
      });
    await Future<void>.delayed(Duration.zero);

    expect(events.map((e) => e.type), [
      ChatEventType.chat,
      ChatEventType.delivered,
    ]);
    final message = events.first.message!;
    expect(message.isOwn, isFalse);
    expect(message.type, ChatMessageType.text);
    expect(message.userType, ChatUserType.user);
    expect(message.sentAt, DateTime.fromMillisecondsSinceEpoch(1765270800000));
    expect(events.last.at, isNotNull);

    await sub.cancel();
    expect(realtime.subscriptions, isEmpty);
  });

  test('publishes the chat event with every field the server needs', () {
    final realtime = FakeRealtimeService();
    final sent = ChatRealtimeDataSourceImpl(realtime).publishMessage(
      ChatMessageModel(
        messageId: 'm1',
        senderId: 'b2',
        receiverId: 'a1',
        isOwn: true,
        message: 'Hi',
        type: ChatMessageType.text,
        userType: ChatUserType.driver,
        sentAt: DateTime.fromMillisecondsSinceEpoch(1765270800000),
      ),
    );
    expect(sent, isTrue);
    expect(realtime.published.single.topic, topic);
    expect(realtime.published.single.payload, {
      'eventType': 'chat',
      'senderId': 'b2',
      'receiverId': 'a1',
      'message': 'Hi',
      'type': 'text',
      'userType': 'driver',
      'messageId': 'm1',
      'sentAt': 1765270800,
      'additionalData': <Object?>[],
    });
  });

  test('read and presence events; nothing publishes while offline', () {
    final realtime = FakeRealtimeService();
    final source = ChatRealtimeDataSourceImpl(realtime);
    expect(source.publishRead(myId: 'b2', peerId: 'a1'), isTrue);
    expect(
      source.publishPresence(myId: 'b2', peerId: 'a1', online: false),
      isTrue,
    );
    expect(realtime.published.map((p) => p.payload['eventType']), [
      'read',
      'isOffline',
    ]);

    realtime.connected = false;
    expect(source.publishRead(myId: 'b2', peerId: 'a1'), isFalse);
  });
}
