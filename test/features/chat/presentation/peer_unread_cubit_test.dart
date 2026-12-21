import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/features/chat/data/models/peer_unread_count_model.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_event.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_message.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/peer_unread_count.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/peer_unread/peer_unread_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_chat_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

ChatEvent _incoming(String id, {bool own = false}) => ChatEvent(
  type: ChatEventType.chat,
  message: ChatMessage(
    messageId: id,
    senderId: own ? 'me' : 'd1',
    receiverId: own ? 'd1' : 'me',
    isOwn: own,
    message: id,
    sentAt: DateTime(2026, 12, 21, 9),
  ),
);

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  group('PeerUnreadCountModel', () {
    test('reads both fields; no chat yet is null + 0', () {
      expect(
        PeerUnreadCountModel.fromJson({
          'conversationId': 'a.b',
          'unreadMessages': 3,
        }),
        const PeerUnreadCount(conversationId: 'a.b', unreadMessages: 3),
      );
      expect(
        PeerUnreadCountModel.fromJson({
          'conversationId': null,
          'unreadMessages': 0,
        }),
        const PeerUnreadCount(),
      );
      expect(PeerUnreadCountModel.fromJson({'message': 'x'}), isNull);
    });
  });

  test('fetches on follow, counts live messages once, ignores own', () async {
    final repo = FakeChatRepository()
      ..peerUnread = const PeerUnreadCount(unreadMessages: 2);
    final cubit = PeerUnreadCubit(chatUseCase: ChatUseCase(repo));
    await cubit.follow('d1');
    expect(repo.calls, ['peerUnread:d1']);
    expect(cubit.state.count, 2);

    repo.eventsController
      ..add(_incoming('m1'))
      ..add(_incoming('m1'))
      ..add(_incoming('m2', own: true));
    await flush();
    expect(cubit.state.count, 3);

    await cubit.close();
    await repo.dispose();
  });

  test('a push from the peer counts once with its MQTT frame', () async {
    final repo = FakeChatRepository();
    final cubit = PeerUnreadCubit(chatUseCase: ChatUseCase(repo));
    await cubit.follow('d1');
    repo.pushEvents
      ..add(
        const ChatEvent(
          type: ChatEventType.chat,
          senderId: 'd1',
          messageId: 'm1',
          conversationId: 'd1.me',
        ),
      )
      ..add(
        const ChatEvent(
          type: ChatEventType.chat,
          senderId: 'other',
          messageId: 'x1',
        ),
      );
    repo.eventsController.add(_incoming('m1'));
    await flush();
    expect(cubit.state.count, 1);
    expect(cubit.state.conversationId, 'd1.me');
    expect(repo.calls, ['peerUnread:d1'], reason: 'no call per message');
    await cubit.close();
    await repo.dispose();
  });

  test('chat open pauses counting; closing clears the badge', () async {
    final repo = FakeChatRepository()
      ..peerUnread = const PeerUnreadCount(unreadMessages: 4);
    final cubit = PeerUnreadCubit(chatUseCase: ChatUseCase(repo));
    await cubit.follow('d1');
    cubit.chatOpened();
    repo.eventsController.add(_incoming('m1'));
    await flush();
    expect(cubit.state.count, 4);
    expect(repo.calls, ['peerUnread:d1']);

    cubit.chatClosed();
    expect(cubit.state.count, 0);
    await cubit.close();
    await repo.dispose();
  });

  test('fetches only on open: a failure or reconnect makes no call', () async {
    final repo = FakeChatRepository()..error = const NoConnectionException();
    final cubit = PeerUnreadCubit(chatUseCase: ChatUseCase(repo));
    await cubit.follow('d1');
    expect(cubit.state.count, 0);

    repo.error = null;
    repo.connection.add(true);
    repo.eventsController.add(_incoming('m1'));
    await flush();
    await cubit.follow('d1');
    expect(cubit.state.count, 1);
    expect(repo.calls, ['peerUnread:d1'], reason: 'one call, on open');
    await cubit.close();
    await repo.dispose();
  });

  test('a new peer starts from 0; null stops', () async {
    final repo = FakeChatRepository()
      ..peerUnread = const PeerUnreadCount(unreadMessages: 2);
    final cubit = PeerUnreadCubit(chatUseCase: ChatUseCase(repo));
    await cubit.follow('d1');
    await cubit.follow(null);
    expect(cubit.state.peerId, isNull);
    expect(cubit.state.count, 0);
    await cubit.close();
    await repo.dispose();
  });
}
