import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_conversation.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_participant.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/conversations/conversations_cubit.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/unread_chats/unread_chats_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../support/fake_chat_repository.dart';
import '../../../support/in_memory_hydrated_storage.dart';

ChatConversation _c(String id, {int unread = 0}) => ChatConversation(
  conversationId: id,
  peer: ChatParticipant(id: 'p$id', name: 'Rider $id'),
  unreadCount: unread,
);

void main() {
  setUp(() => HydratedBloc.storage = InMemoryHydratedStorage());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  test('loads, pages while full pages come, deletes locally', () async {
    final full = [
      for (var i = 0; i < AppConstants.defaultPageSize; i++) _c('$i'),
    ];
    final repo = FakeChatRepository()
      ..conversations = {
        0: full,
        full.length: [_c('last', unread: 2)],
      };
    final cubit = ConversationsCubit(chatUseCase: ChatUseCase(repo));
    await cubit.load();
    expect(cubit.state.conversations, hasLength(full.length));
    expect(cubit.state.hasMore, isTrue);

    await cubit.loadMore();
    expect(repo.calls.last, 'inbox:${full.length}:');
    expect(cubit.state.hasMore, isFalse);

    cubit.markRead('last');
    expect(cubit.state.conversations!.last.unreadCount, 0);

    await cubit.delete('0');
    expect(repo.calls.last, 'delete:0');
    expect(
      cubit.state.conversations!.any((c) => c.conversationId == '0'),
      isFalse,
    );
    expect(cubit.state.successMessage, '');

    // Cached first page opens without a fetch.
    await cubit.load();
    expect(repo.calls.where((c) => c.startsWith('inbox:0')), hasLength(1));
    await cubit.close();
  });

  test('search waits for typing to pause, then reloads by name', () async {
    final repo = FakeChatRepository()
      ..conversations = {
        0: [_c('a')],
      };
    final cubit = ConversationsCubit(chatUseCase: ChatUseCase(repo));
    await cubit.load();
    cubit
      ..search('Sa')
      ..search('Sam ');
    await Future<void>.delayed(AppMotion.searchDebounce * 2);
    expect(repo.calls.where((c) => c.startsWith('inbox:0:Sa')), [
      'inbox:0:Sam',
    ]);
    expect(
      cubit.toJson(cubit.state),
      isNull,
      reason: 'searches are not cached',
    );
    await cubit.close();
  });

  test('a chat push refreshes the inbox and the unread badge', () async {
    final repo = FakeChatRepository()
      ..conversations = {
        0: [_c('a')],
      }
      ..unreadCount = 1;
    final inbox = ConversationsCubit(chatUseCase: ChatUseCase(repo));
    final unread = UnreadChatsCubit(chatUseCase: ChatUseCase(repo));
    await inbox.load();
    await unread.load();
    await unread.load();
    expect(unread.state, 1);
    expect(
      repo.calls.where((c) => c == 'unread'),
      hasLength(1),
      reason: 'once',
    );

    repo
      ..unreadCount = 3
      ..calls.clear()
      ..pushes.add('a.b');
    await flush();
    expect(repo.calls, containsAll(['inbox:0:', 'unread']));
    expect(unread.state, 3);
    await inbox.close();
    await unread.close();
  });
}
