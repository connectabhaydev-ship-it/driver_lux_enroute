import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/utils/json_utils.dart';
import '../../../domain/entities/chat_conversation.dart';
import '../../../domain/entities/chat_page.dart';
import '../../../domain/entities/peer_unread_count.dart';
import '../../chat_config.dart';
import '../../models/chat_conversation_model.dart';
import '../../models/chat_message_model.dart';
import '../../models/chat_participant_model.dart';
import '../../models/peer_unread_count_model.dart';

abstract class ChatRemoteDataSource {
  /// History with [peerId]: [offset] 0 is the newest page, oldest first.
  Future<ChatPage> getMessages({
    required String peerId,
    required int offset,
    required int limit,
    String? myId,
  });

  /// One page of the inbox, optionally filtered by the other person's name.
  Future<List<ChatConversation>> getConversations({
    required int offset,
    required int limit,
    String? search,
    String? myId,
  });

  /// Conversations with unread messages.
  Future<int> getUnreadCount();

  /// Messages from [peerId] we haven't read.
  Future<PeerUnreadCount> getPeerUnreadCount(String peerId);

  /// Hides [conversationId] for us; the server's readable message (`''`
  /// when it only says Success).
  Future<String> deleteConversation(String conversationId);
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  ChatRemoteDataSourceImpl(this._api, this._config);

  final ApiService _api;
  final ChatConfig _config;

  /// `GET /api/chat/individual?<peer key>=&offset=&limit=` →
  /// `data.{ chatList, currentUser, totalCount }`.
  @override
  Future<ChatPage> getMessages({
    required String peerId,
    required int offset,
    required int limit,
    String? myId,
  }) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.chatIndividual,
      queryParams: {
        _config.peerQueryKey: peerId,
        'offset': offset,
        'limit': limit,
      },
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    final messages = ChatMessageModel.listFromJson(
      data['chatList'],
      myId: myId,
    );
    return ChatPage(
      messages: messages,
      totalCount: JsonUtils.toInt(data['totalCount']) ?? messages.length,
      currentUser: ChatParticipantModel.fromJson(data['currentUser']),
    );
  }

  /// `GET /api/chat/summary?offset=&limit=[&text=]` →
  /// `data.chatSummaryList[]`.
  @override
  Future<List<ChatConversation>> getConversations({
    required int offset,
    required int limit,
    String? search,
    String? myId,
  }) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.chatSummary,
      queryParams: {
        'offset': offset,
        'limit': limit,
        if (search != null && search.isNotEmpty) 'text': search,
      },
    );
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final list = data is Map<String, dynamic> ? data['chatSummaryList'] : data;
    if (list is! List) throw DataFormatException(appL10n.kSomethingWentWrong);
    return ChatConversationModel.listFromJson(list, myId: myId);
  }

  /// `GET /api/chat/unreadCount` → `data.unreadChats`.
  @override
  Future<int> getUnreadCount() async {
    final json = await _api.getApiService(url: ApiEndpoints.chatUnreadCount);
    final data = json is Map<String, dynamic> ? json['data'] : null;
    final count = data is Map<String, dynamic>
        ? JsonUtils.toInt(data['unreadChats'])
        : null;
    if (count == null) throw DataFormatException(appL10n.kSomethingWentWrong);
    return count;
  }

  /// `GET /api/v1/chat/unreadCount?peerId=` →
  /// `data.{ conversationId, unreadMessages }`.
  @override
  Future<PeerUnreadCount> getPeerUnreadCount(String peerId) async {
    final json = await _api.getApiService(
      url: ApiEndpoints.chatUnreadCount,
      queryParams: {'peerId': peerId},
    );
    final count = PeerUnreadCountModel.fromJson(
      json is Map<String, dynamic> ? json['data'] : null,
    );
    if (count == null) throw DataFormatException(appL10n.kSomethingWentWrong);
    return count;
  }

  /// `DELETE /api/chat/{conversationId}`.
  @override
  Future<String> deleteConversation(String conversationId) async {
    final json = await _api.deleteApiService(
      url: ApiEndpoints.chatConversation(conversationId),
    );
    return ApiMessage.readable(json);
  }
}
