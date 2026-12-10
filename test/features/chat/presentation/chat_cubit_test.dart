import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_event.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_message.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_page.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/chat/chat_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_chat_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

ChatMessage _msg(String id, {bool own = false, int minute = 0}) => ChatMessage(
  messageId: id,
  senderId: own ? 'me' : 'peer',
  receiverId: own ? 'peer' : 'me',
  isOwn: own,
  message: id,
  sentAt: DateTime(2026, 12, 9, 9, minute),
);

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  ChatCubit cubitFor(FakeChatRepository repo) =>
      ChatCubit(peerId: 'peer', chatUseCase: ChatUseCase(repo));

  test(
    'open: presence, newest page, then older pages from serverCount',
    () async {
      final repo = FakeChatRepository(
        pages: {
          0: ChatPage(
            messages: [_msg('b', minute: 2), _msg('c', minute: 3)],
            totalCount: 3,
          ),
          2: ChatPage(messages: [_msg('a', minute: 1)], totalCount: 3),
        },
      );
      final cubit = cubitFor(repo);
      await cubit.open();
      expect(repo.calls, ['presence:true', 'get:0']);
      expect(cubit.state.messages!.map((m) => m.messageId), ['b', 'c']);
      expect(cubit.state.hasMore, isTrue);

      await cubit.loadMore();
      expect(repo.calls.last, 'get:2');
      expect(cubit.state.messages!.map((m) => m.messageId), ['a', 'b', 'c']);
      expect(cubit.state.hasMore, isFalse);

      await cubit.close();
      expect(repo.calls.last, 'presence:false');
    },
  );

  test(
    'send is optimistic; the echo marks it sent, receipts advance it',
    () async {
      final repo = FakeChatRepository(pages: {0: const ChatPage()});
      final cubit = cubitFor(repo);
      await cubit.open();

      cubit.send('  ');
      expect(cubit.state.messages, isEmpty, reason: 'blank is ignored');

      cubit.send('Hi');
      final sent = cubit.state.messages!.single;
      expect(sent.status, ChatMessageStatus.sending);

      repo.eventsController.add(
        ChatEvent(type: ChatEventType.chat, message: sent),
      );
      await flush();
      expect(cubit.state.messages!.single.status, ChatMessageStatus.sent);

      repo.eventsController.add(
        ChatEvent(
          type: ChatEventType.delivered,
          receiverId: 'peer',
          messageId: sent.messageId,
        ),
      );
      await flush();
      expect(cubit.state.messages!.single.status, ChatMessageStatus.delivered);

      repo.eventsController.add(
        const ChatEvent(type: ChatEventType.read, senderId: 'peer'),
      );
      await flush();
      expect(cubit.state.messages!.single.status, ChatMessageStatus.read);

      // A late echo never moves it back.
      repo.eventsController.add(
        ChatEvent(type: ChatEventType.chat, message: sent),
      );
      await flush();
      expect(cubit.state.messages!.single.status, ChatMessageStatus.read);
      await cubit.close();
    },
  );

  test(
    'an incoming message is appended and marked read; presence shows',
    () async {
      final repo = FakeChatRepository(pages: {0: const ChatPage()});
      final cubit = cubitFor(repo);
      await cubit.open();
      repo.eventsController
        ..add(ChatEvent(type: ChatEventType.chat, message: _msg('x')))
        ..add(const ChatEvent(type: ChatEventType.isOnline, senderId: 'peer'));
      await flush();
      expect(cubit.state.messages!.single.messageId, 'x');
      expect(repo.calls, contains('read'));
      expect(cubit.state.peerOnline, isTrue);
      await cubit.close();
    },
  );

  test('a failed send can be retried; a refresh keeps it', () async {
    final repo = FakeChatRepository(
      pages: {
        0: ChatPage(messages: [_msg('a')], totalCount: 1),
      },
      publishSucceeds: false,
    );
    final cubit = cubitFor(repo);
    await cubit.open();
    cubit.send('Hello');
    final failed = cubit.state.messages!.last;
    expect(failed.status, ChatMessageStatus.failed);

    await cubit.refresh();
    expect(cubit.state.messages!.map((m) => m.messageId), [
      'a',
      failed.messageId,
    ]);

    repo.publishSucceeds = true;
    await cubit.retry(failed.messageId);
    expect(repo.calls.last, 'resend:${failed.messageId}');
    expect(cubit.state.messages!.last.status, ChatMessageStatus.sending);
    await cubit.close();
  });

  test('a reconnect re-reads the newest page', () async {
    final repo = FakeChatRepository(pages: {0: const ChatPage()});
    final cubit = cubitFor(repo);
    await cubit.open();
    repo.calls.clear();
    repo.connection.add(true);
    await flush();
    expect(repo.calls, ['presence:true', 'get:0']);
    await cubit.close();
  });

  test(
    'a message lost in a disconnect is published again on reconnect',
    () async {
      final repo = FakeChatRepository(pages: {0: const ChatPage()});
      final cubit = cubitFor(repo);
      await cubit.open();
      cubit.send('Hi');
      final id = cubit.state.messages!.single.messageId;

      await cubit.refresh();
      expect(
        repo.calls,
        isNot(contains('resend:$id')),
        reason: 'still in flight on a live connection',
      );

      repo.connection.add(false);
      await flush();
      repo.connection.add(true);
      await flush();
      expect(repo.calls.where((c) => c == 'resend:$id'), hasLength(1));
      expect(cubit.state.messages!.single.status, ChatMessageStatus.sending);

      repo.publishSucceeds = false;
      repo.connection.add(false);
      await flush();
      repo.connection.add(true);
      await flush();
      expect(cubit.state.messages!.single.status, ChatMessageStatus.failed);
      await cubit.close();
    },
  );

  test('a lost message the server already has is not sent twice', () async {
    final repo = FakeChatRepository(pages: {0: const ChatPage()});
    final cubit = cubitFor(repo);
    await cubit.open();
    cubit.send('Hi');
    final sent = cubit.state.messages!.single;
    repo.pages = {
      0: ChatPage(
        messages: [sent.copyWith(status: ChatMessageStatus.sent)],
        totalCount: 1,
      ),
    };
    repo.connection.add(false);
    await flush();
    repo.connection.add(true);
    await flush();
    expect(repo.calls.where((c) => c.startsWith('resend:')), isEmpty);
    expect(cubit.state.messages!.single.status, ChatMessageStatus.sent);
    await cubit.close();
  });

  test(
    'cache: newest messages only; a message still sending restores as failed',
    () {
      final cubit = cubitFor(FakeChatRepository());
      final json = cubit.toJson(
        ChatState(
          messages: [
            _msg('a'),
            _msg('b', own: true).copyWith(status: ChatMessageStatus.sending),
          ],
          totalCount: 1,
        ),
      )!;
      final restored = cubit.fromJson(json)!;
      expect(restored.messages!.map((m) => m.messageId), ['a', 'b']);
      expect(restored.messages!.last.status, ChatMessageStatus.failed);
      expect(restored.messages!.last.isOwn, isTrue);
      expect(restored.apiStatus, ApiStatus.initial);
      expect(cubit.fromJson(const {'messages': 'bad'})?.messages, isEmpty);
    },
  );

  test(
    'an image shows from the file, uploads, then the echo marks it sent',
    () async {
      final repo = FakeChatRepository(pages: {0: const ChatPage()});
      final cubit = cubitFor(repo);
      await cubit.open();
      await cubit.sendImage('/tmp/a.jpg');
      final image = cubit.state.messages!.single;
      expect(image.isImage, isTrue);
      expect(image.localImagePath, '/tmp/a.jpg');
      expect(image.imageUrl, 'https://cdn.test/a.jpg');
      expect(image.status, ChatMessageStatus.sending);

      repo.eventsController.add(
        ChatEvent(type: ChatEventType.chat, message: image),
      );
      await flush();
      expect(cubit.state.messages!.single.status, ChatMessageStatus.sent);
      await cubit.close();
    },
  );

  test('a failed upload is retried through the upload again', () async {
    final repo = FakeChatRepository(pages: {0: const ChatPage()})
      ..uploadedUrl = null;
    final cubit = cubitFor(repo);
    await cubit.open();
    await cubit.sendImage('/tmp/a.jpg');
    final failed = cubit.state.messages!.single;
    expect(failed.status, ChatMessageStatus.failed);

    repo.uploadedUrl = 'https://cdn.test/b.jpg';
    await cubit.retry(failed.messageId);
    expect(repo.calls.where((c) => c.startsWith('image:')), hasLength(2));
    expect(cubit.state.messages!.single.imageUrl, 'https://cdn.test/b.jpg');
    await cubit.close();
  });
}
