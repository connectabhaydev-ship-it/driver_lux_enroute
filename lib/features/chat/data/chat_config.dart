import 'package:meta/meta.dart';

import '../../../core/enums/enums.dart';

/// The only part of chat that differs between the apps, set in
/// `inject_chat.dart`: who we are, and the history query key for the other
/// person (`userId` from the driver app, `driverId` from the customer app).
@immutable
class ChatConfig {
  const ChatConfig({required this.userType, required this.peerQueryKey});

  final ChatUserType userType;
  final String peerQueryKey;
}
