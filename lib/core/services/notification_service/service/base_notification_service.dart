import '../model/push_notification_model.dart';

/// Push notifications contract. The implementation is
/// `FcmNotificationService` (Firebase Cloud Messaging).
abstract class BaseNotificationService {
  /// Sets up channels and listeners and handles the notification that
  /// launched the app. Asks for no permission. Safe to call more than once.
  /// Never throws: without Firebase, push notifications stay off.
  Future<void> init();

  /// Shows the system permission dialog the first time (Android 13+, iOS);
  /// later calls return the saved answer. Call it where notifications are
  /// needed (dashboard), not at startup. Never throws.
  Future<void> requestPermission();

  /// This device's push token, sent to the API as `deviceToken`. Null when
  /// push notifications are unavailable (no Firebase config, no network).
  Future<String?> deviceToken();

  /// Pushes received while the app is open (foreground), once each. Screens
  /// use it to update the data a push is about. Taps and background pushes
  /// aren't on it: a tap opens its screen, which loads what it shows.
  Stream<PushNotificationModel> get pushes;

  /// The chat on screen (`conversationId`), or null. Its `newMessage`
  /// pushes still reach [pushes] but show no banner on Android (iOS shows
  /// its own foreground banner).
  void setOpenConversation(String? conversationId);
}
