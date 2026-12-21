import '../../core/enums/enums.dart';
import '../../injection_container.dart';
import 'data/chat_config.dart';
import 'data/data_sources/realtime/chat_realtime_data_source.dart';
import 'data/data_sources/remote/chat_remote_data_source.dart';
import 'data/repositories/chat_repository_impl.dart';
import 'domain/repositories/chat_repository.dart';
import 'domain/use_cases/chat_use_case.dart';
import 'presentation/bloc/chat/chat_cubit.dart';
import 'presentation/bloc/conversations/conversations_cubit.dart';
import 'presentation/bloc/peer_unread/peer_unread_cubit.dart';
import 'presentation/bloc/unread_chats/unread_chats_cubit.dart';

/// Chat feature (same code in the customer and driver apps; only
/// [ChatConfig] differs): data sources over REST and the shared realtime
/// connection, then one cubit per conversation (keyed by the other
/// person's id).
void injectChat() {
  getIt
    // Driver app: we're the driver; history takes the rider as `userId`.
    ..registerLazySingleton(
      () => const ChatConfig(
        userType: ChatUserType.driver,
        peerQueryKey: 'userId',
      ),
    )
    ..registerLazySingleton<ChatRemoteDataSource>(
      () => ChatRemoteDataSourceImpl(getIt(), getIt()),
    )
    ..registerLazySingleton<ChatRealtimeDataSource>(
      () => ChatRealtimeDataSourceImpl(getIt()),
    )
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositoryImpl(
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
        getIt(),
      ),
    )
    ..registerLazySingleton(() => ChatUseCase(getIt()))
    ..registerFactory(() => ConversationsCubit(chatUseCase: getIt()))
    ..registerFactory(() => UnreadChatsCubit(chatUseCase: getIt()))
    ..registerFactory(() => PeerUnreadCubit(chatUseCase: getIt()))
    ..registerFactoryParam<ChatCubit, String, void>(
      (peerId, _) => ChatCubit(peerId: peerId, chatUseCase: getIt()),
    );
}
