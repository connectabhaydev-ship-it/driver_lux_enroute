import '../../../enums/permission_access.dart';
import '../model/push_notification_model.dart';

/// Push notifications contract. The implementation is
/// `FcmNotificationService` (Firebase Cloud Messaging).
abstract class BaseNotificationService {
  /// Sets up channels and listeners and handles the notification that
  /// launched the app. Asks for no permission. Safe to call more than once.
  /// Never throws: without Firebase, push notifications stay off.
  Future<void> init();

  /// Shows the system permission dialog the first time (Android 13+, iOS);
  /// later calls return the saved answer; when they were refused for good
  /// before, offers the settings instead (ride offers arrive by push). Call it where notifications
  /// are needed (dashboard), not at startup. Never throws.
  Future<void> requestPermission();

  /// Whether notifications are on; asks for nothing. Granted when push is
  /// unavailable (no Firebase config): there is nothing to turn on.
  Future<PermissionAccess> access();

  /// Asks with the system prompt only, for callers that explain it
  /// themselves.
  Future<PermissionAccess> prompt();

  /// This device's push token, sent to the API as `deviceToken`. Null when
  /// push notifications are unavailable (no Firebase config, no network).
  Future<String?> deviceToken();

  /// Pushes received while the app is open (foreground) and tapped pushes
  /// (background / launch), once each. Screens and repositories use it to
  /// update the data a push is about. A push that arrives in the background
  /// and isn't tapped never reaches it.
  Stream<PushNotificationModel> get pushes;

  /// The chat on screen (`conversationId`), or null. Its `newMessage`
  /// pushes still reach [pushes] but show no banner on Android (iOS shows
  /// its own foreground banner).
  void setOpenConversation(String? conversationId);
}
