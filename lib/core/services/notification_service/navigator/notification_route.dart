import 'package:meta/meta.dart';

import '../../../constants/route_paths.dart';
import '../../../enums/notification_navigation_readiness.dart';
import '../../../enums/push_notification_type.dart';
import '../model/push_notification_model.dart';

/// Where tapping a notification takes the user. Decided by
/// [resolveNotificationRoute]; opened by `NotificationNavigator`.
/// New destinations are new subclasses (plus a case in the resolver).
@immutable
sealed class NotificationRoute {
  const NotificationRoute();

  /// The app location this route opens.
  String get location;

  /// Pushed over the current screen (back returns there) instead of
  /// replacing the stack.
  bool get push => false;
}

/// A chat message: the conversation with its sender.
final class ChatNotificationRoute extends NotificationRoute {
  const ChatNotificationRoute({required this.peerId, this.name});

  final String peerId;
  final String? name;

  @override
  String get location => RoutePaths.chatLink(peerId, name: name);

  @override
  bool get push => true;
}

/// A ride push: the Upcoming Rides tab, where the ride (or the offer) is
/// listed. The list itself is refreshed by the push
/// (`RideUpdatesRepository`), so it shows the change.
final class RidesNotificationRoute extends NotificationRoute {
  const RidesNotificationRoute();

  @override
  String get location => RoutePaths.upcomingRides;
}

/// =============================================================
/// 🧭 Decide Where A Push Goes
/// =============================================================
/// From the push's `type`, never guessed. Null = no screen to open (the
/// app just comes to the front).
NotificationRoute? resolveNotificationRoute(PushNotificationModel push) =>
    switch (push.type) {
      PushNotificationType.newMessage when push.senderId != null =>
        ChatNotificationRoute(peerId: push.senderId!, name: push.senderName),
      final type when type.isRideUpdate => const RidesNotificationRoute(),
      _ => null,
    };

/// =============================================================
/// 🚦 Can It Open Now?
/// =============================================================
/// • No router yet / splash screen → [NotificationNavigationReadiness.wait].
/// • Signed out → [NotificationNavigationReadiness.drop]: after signing in
///   the user expects Home, not an old push's screen.
/// • Otherwise → [NotificationNavigationReadiness.ready].
NotificationNavigationReadiness notificationReadiness({
  required String? currentLocation,
  required String splashLocation,
  required bool signedIn,
}) {
  if (currentLocation == null || currentLocation == splashLocation) {
    return NotificationNavigationReadiness.wait;
  }
  if (!signedIn) return NotificationNavigationReadiness.drop;
  return NotificationNavigationReadiness.ready;
}
