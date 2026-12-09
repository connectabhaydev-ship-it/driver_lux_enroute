import 'dart:async';

import '../../../../../core/enums/enums.dart';
import '../../../../../core/services/realtime_service/realtime_service.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/chat_event.dart';
import '../../models/chat_message_model.dart';

abstract class ChatRealtimeDataSource {
  /// Frames on the conversation of [myId] and [peerId]; the topic is
  /// subscribed while listened to.
  Stream<ChatEvent> events({required String myId, required String peerId});

  Stream<bool> get connectionChanges;

  /// Publishes a `chat` event (QoS 1); false when not connected.
  bool publishMessage(ChatMessageModel message);

  /// `read`: [myId] read everything [peerId] sent.
  bool publishRead({required String myId, required String peerId});

  /// `isOnline` / `isOffline`: [myId] opened or closed the chat.
  bool publishPresence({
    required String myId,
    required String peerId,
    required bool online,
  });
}

class ChatRealtimeDataSourceImpl implements ChatRealtimeDataSource {
  ChatRealtimeDataSourceImpl(this._realtime);

  final BaseRealtimeService _realtime;

  String _topic(String a, String b) =>
      _realtime.topics.chat(RealtimeTopics.conversationId(a, b));

  @override
  Stream<bool> get connectionChanges => _realtime.connectionChanges;

  @override
  Stream<ChatEvent> events({required String myId, required String peerId}) {
    final topic = _topic(myId, peerId);
    StreamSubscription<RealtimeMessage>? frames;
    late final StreamController<ChatEvent> controller;
    controller = StreamController<ChatEvent>(
      onListen: () {
        _realtime.subscribe(topic);
        frames = _realtime.messages(topic).listen((frame) {
          final event = _toEvent(frame.payload, myId);
          if (event != null) controller.add(event);
        });
      },
      onCancel: () async {
        _realtime.unsubscribe(topic);
        await frames?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  bool publishMessage(ChatMessageModel message) => _realtime.publish(
    _topic(message.senderId, message.receiverId),
    message.toEvent(),
    qos: RealtimeQos.atLeastOnce,
  );

  @override
  bool publishRead({required String myId, required String peerId}) =>
      _realtime.publish(_topic(myId, peerId), {
        'eventType': ChatEventType.read.name,
        'senderId': myId,
        'receiverId': peerId,
      }, qos: RealtimeQos.atLeastOnce);

  @override
  bool publishPresence({
    required String myId,
    required String peerId,
    required bool online,
  }) => _realtime.publish(_topic(myId, peerId), {
    'eventType':
        (online ? ChatEventType.isOnline : ChatEventType.isOffline).name,
    'senderId': myId,
    'receiverId': peerId,
  }, qos: RealtimeQos.atLeastOnce);

  /// Unknown or empty frames are ignored (null).
  static ChatEvent? _toEvent(Map<String, dynamic>? json, String myId) {
    if (json == null) return null;
    final type = ChatEventType.fromApi(json['eventType'] as String?);
    if (type == null) return null;
    final message = type == ChatEventType.chat
        ? ChatMessageModel.fromJson(json, myId: myId)
        : null;
    if (type == ChatEventType.chat && message == null) return null;
    return ChatEvent(
      type: type,
      senderId: JsonUtils.toText(json['senderId']),
      receiverId: JsonUtils.toText(json['receiverId']),
      messageId: JsonUtils.toText(json['messageId']),
      conversationId: JsonUtils.toText(json['conversationId']),
      message: message,
      at: JsonUtils.fromEpochSeconds(json['deliveredAt']),
    );
  }
}
