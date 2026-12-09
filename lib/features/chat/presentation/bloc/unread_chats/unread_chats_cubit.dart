import 'dart:async';

import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../domain/use_cases/chat_use_case.dart';

/// Conversations with unread messages (the Messages badge), cached so the
/// badge shows at once. Fetched on first open, then again when a chat push
/// arrives or the inbox is left (counts changed); a failure keeps the last
/// count, silently (a badge is background data).
class UnreadChatsCubit extends HydratedCubit<int> {
  UnreadChatsCubit({required ChatUseCase chatUseCase})
    : _chat = chatUseCase,
      super(0) {
    _pushes = _chat.newMessagePushes.listen((_) => unawaited(refresh()));
  }

  final ChatUseCase _chat;
  late final StreamSubscription<String?> _pushes;
  bool _loaded = false;

  /// First open: one fetch per app run.
  Future<void> load() async {
    if (_loaded) return;
    await refresh();
  }

  Future<void> refresh() async {
    final result = await _chat.getUnreadCount();
    if (isClosed) return;
    result.fold((_) {}, (count) {
      _loaded = true;
      emit(count);
    });
  }

  @override
  Future<void> close() async {
    await _pushes.cancel();
    return super.close();
  }

  @override
  int? fromJson(Map<String, dynamic> json) => (json['count'] as num?)?.toInt();

  @override
  Map<String, dynamic>? toJson(int state) => {'count': state};
}
