import 'package:driver_lux_enroute/features/chat/data/models/chat_message_model.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatMessageModel.fromJson', () {
    test('a history item with only _id is parsed, _id as its id', () {
      final message = ChatMessageModel.fromJson(const {
        '_id': '6b1a41c78a485169f55b6362',
        'senderId': 'me',
        'receiverId': 'peer',
        'message': 'Hlw',
        'type': 'text',
        'sentAt': 1796882887,
        'isOwnMessage': true,
        'isDelivered': true,
        'isRead': true,
      });

      expect(message, isNotNull);
      expect(message!.messageId, '6b1a41c78a485169f55b6362');
      expect(message.serverId, '6b1a41c78a485169f55b6362');
      expect(message.isOwn, isTrue);
    });

    test('messageId wins over _id when both are sent', () {
      final message = ChatMessageModel.fromJson(const {
        '_id': 'server',
        'messageId': 'client',
        'senderId': 'me',
      });

      expect(message!.messageId, 'client');
    });

    test('an item without any id is dropped', () {
      expect(ChatMessageModel.fromJson(const {'senderId': 'me'}), isNull);
    });
  });

  group('ChatMessage.isSameAs', () {
    ChatMessage msg(String id, {String text = 'Hi', int ms = 1796882903000}) =>
        ChatMessage(
          messageId: id,
          senderId: 'me',
          receiverId: 'peer',
          isOwn: true,
          message: text,
          sentAt: DateTime.fromMillisecondsSinceEpoch(ms),
        );
    final history = msg('serverId');

    test('a live copy (other id, same second) is the same message', () {
      expect(msg('clientUuid', ms: 1796882903456).isSameAs(history), isTrue);
    });

    test('other text or another second is a different message', () {
      expect(msg('x', text: 'Hey').isSameAs(history), isFalse);
      expect(msg('x', ms: 1796882904000).isSameAs(history), isFalse);
    });
  });
}
