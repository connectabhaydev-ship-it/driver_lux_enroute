import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_conversation.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_message.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_page.dart';
import 'package:driver_lux_enroute/features/chat/domain/entities/chat_participant.dart';
import 'package:driver_lux_enroute/features/chat/domain/use_cases/chat_use_case.dart';
import 'package:driver_lux_enroute/features/chat/presentation/args/chat_args.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/chat/chat_cubit.dart';
import 'package:driver_lux_enroute/features/chat/presentation/bloc/conversations/conversations_cubit.dart';
import 'package:driver_lux_enroute/features/chat/presentation/screens/chat_screen.dart';
import 'package:driver_lux_enroute/features/chat/presentation/screens/conversations_screen.dart';
import 'package:driver_lux_enroute/injection_container.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/auth_test_harness.dart';
import '../../../support/fake_chat_repository.dart';

void main() {
  setUp(setUpAuthScreens);
  tearDown(getIt.reset);

  const args = ChatArgs(peerId: 'peer', name: 'Sam Rider');

  FakeChatRepository useRepository(
    Map<int, ChatPage> pages, {
    bool publishSucceeds = true,
  }) {
    final repo = FakeChatRepository(
      pages: pages,
      publishSucceeds: publishSucceeds,
    );
    getIt.registerFactoryParam<ChatCubit, String, void>(
      (peerId, _) => ChatCubit(peerId: peerId, chatUseCase: ChatUseCase(repo)),
    );
    return repo;
  }

  testWidgets('ChatWidgetKeys are wired (empty chat → first message)', (
    tester,
  ) async {
    final repo = useRepository({0: const ChatPage()}, publishSucceeds: false);
    await tester.pumpWidget(authApp(const ChatScreen(args: args)));
    await tester.pumpAndSettle();
    for (final key in [
      ChatWidgetKeys.page,
      ChatWidgetKeys.appBar,
      ChatWidgetKeys.emptyState,
      ChatWidgetKeys.messageField,
      ChatWidgetKeys.attachButton,
      ChatWidgetKeys.sendButton,
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    expect(find.text('Sam Rider'), findsOneWidget);

    await tester.enterText(
      find.byKey(ChatWidgetKeys.messageField),
      'On my way',
    );
    await tester.tap(find.byKey(ChatWidgetKeys.sendButton));
    await tester.pumpAndSettle();
    expect(repo.calls, contains('send:On my way'));
    expect(find.byKey(ChatWidgetKeys.messageList), findsOneWidget);
    expect(find.byKey(ChatWidgetKeys.messageBubble('local0')), findsOneWidget);

    // The publish failed: tap to retry.
    await tester.tap(find.byKey(ChatWidgetKeys.retryLink('local0')));
    await tester.pumpAndSettle();
    expect(repo.calls, contains('resend:local0'));
  });

  testWidgets('history shows bubbles with a day divider', (tester) async {
    final at = DateTime.now();
    useRepository({
      0: ChatPage(
        messages: [
          ChatMessage(
            messageId: 'm1',
            senderId: 'peer',
            receiverId: 'me',
            isOwn: false,
            message: 'Hi',
            sentAt: at,
          ),
          ChatMessage(
            messageId: 'm2',
            senderId: 'me',
            receiverId: 'peer',
            isOwn: true,
            message: 'Hello',
            sentAt: at,
          ),
        ],
        totalCount: 2,
      ),
    });
    await tester.pumpWidget(authApp(const ChatScreen(args: args)));
    await tester.pumpAndSettle();
    expect(find.byKey(ChatWidgetKeys.messageBubble('m1')), findsOneWidget);
    expect(find.byKey(ChatWidgetKeys.messageBubble('m2')), findsOneWidget);
    expect(find.text('TODAY'), findsOneWidget);
    expect(find.byKey(ChatWidgetKeys.emptyState), findsNothing);
  });

  testWidgets('ChatWidgetKeys are wired (photo message)', (tester) async {
    useRepository({
      0: ChatPage(
        messages: [
          ChatMessage(
            messageId: 'm3',
            senderId: 'me',
            receiverId: 'peer',
            isOwn: true,
            type: ChatMessageType.image,
            additionalData: const [
              {'path': '/missing/photo.jpg'},
            ],
            sentAt: DateTime.now(),
          ),
        ],
        totalCount: 1,
      ),
    });
    await tester.pumpWidget(authApp(const ChatScreen(args: args)));
    await tester.pumpAndSettle();
    expect(find.byKey(ChatWidgetKeys.imageMessage('m3')), findsOneWidget);
  });

  testWidgets('ChatWidgetKeys are wired (Messages → delete)', (tester) async {
    final repo = FakeChatRepository()
      ..conversations = {
        0: [
          const ChatConversation(
            conversationId: 'me.peer',
            peer: ChatParticipant(id: 'peer', name: 'Sam Rider'),
            unreadCount: 2,
          ),
        ],
      };
    getIt.registerFactory(
      () => ConversationsCubit(chatUseCase: ChatUseCase(repo)),
    );
    await tester.pumpWidget(authApp(const ConversationsScreen()));
    await tester.pumpAndSettle();
    for (final key in [
      ChatWidgetKeys.conversationsPage,
      ChatWidgetKeys.conversationsSearchField,
      ChatWidgetKeys.conversationsList,
      ChatWidgetKeys.conversationTile('me.peer'),
      ChatWidgetKeys.conversationNameText('me.peer'),
      ChatWidgetKeys.conversationUnreadBadge('me.peer'),
    ]) {
      expect(find.byKey(key), findsOneWidget, reason: '$key');
    }
    // No band under the list: it scrolls right down to the bottom.
    expect(
      tester.getRect(find.byKey(ChatWidgetKeys.conversationsList)).bottom,
      tester.getRect(find.byKey(ChatWidgetKeys.conversationsPage)).bottom,
    );

    await tester.longPress(
      find.byKey(ChatWidgetKeys.conversationTile('me.peer')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(ChatWidgetKeys.deleteDialog), findsOneWidget);
    await tester.tap(find.byKey(ChatWidgetKeys.deleteConfirmButton));
    await tester.pumpAndSettle();
    expect(repo.calls, contains('delete:me.peer'));
    expect(find.byKey(ChatWidgetKeys.conversationsEmptyState), findsOneWidget);
  });
}
