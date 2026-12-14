import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../enums/notification_channel_kind.dart';
import '../../../enums/push_notification_type.dart';
import '../../../localization/l10n/app_localizations.dart';
import '../../logger_service/logger_service.dart';
import '../model/push_notification_model.dart';

/// Wraps `flutter_local_notifications`: Android channels, showing a push the
/// OS didn't show itself, and reading which notification launched the app.
/// FCM itself lives in `FcmNotificationService`.
class LocalNotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _tag = 'Notifications';

  /// Small status-bar icon (Android drawable / mipmap resource).
  static const String _androidIcon = '@drawable/ic_notification';

  /// iOS only (`AppDelegate`): removes a delivered notification by its
  /// string id (the APNs collapse id), which this plugin can't address.
  static const MethodChannel _iosChannel = MethodChannel(
    'com.luxenroute.driver/notifications',
  );
  static const String _removeDelivered = 'removeDelivered';

  /// Name of the port the running app listens on for pushes that reached
  /// [firebaseMessagingBackgroundHandler] instead of `onMessage`.
  static const String backgroundPushPort = 'background_push_port';

  /// ==============================================================
  /// 🛠️ Local Notifications Initialization
  /// ==============================================================
  /// [onTap] runs when the user taps a local notification while the app is
  /// running (foreground or background). A tap that **launched** the app is
  /// read with [launchPayload] instead.
  Future<void> init({void Function(String? payload)? onTap}) async {
    // --- Android: small icon shown in the status bar ---
    const android = AndroidInitializationSettings(_androidIcon);

    // --- iOS: permissions are asked by FCM (`requestPermission`), not here,
    //     so the plugin must not trigger its own system dialog ---
    const darwin = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(android: android, iOS: darwin),
      onDidReceiveNotificationResponse: (response) {
        AppLogger.debug('📩 Local notification tapped', tag: _tag);
        onTap?.call(response.payload);
      },
    );
  }

  /// ──────────────────────────────────────────────────────────────
  ///  🔔 ANDROID NOTIFICATION CHANNELS (Mandatory for Android 8.0+)
  /// ──────────────────────────────────────────────────────────────
  /// • 🗂️ Each channel = a category of notifications
  ///   ([NotificationChannelKind]); notifications in one channel share
  ///   importance, sound and vibration.
  /// • ⚙️ Users can mute or change each channel in the system settings.
  /// • 🏷️ Names come from translations, so this runs in the foreground
  ///   only; running it again updates the names after a language change.
  /// ⚠️ Importance and sound are fixed once a channel exists: bump the
  ///    channel id (`_v2`) to change them.
  Future<void> createChannels(AppLocalizations l10n) async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;
    for (final kind in NotificationChannelKind.values) {
      await android.createNotificationChannel(kind.androidChannel(l10n));
    }
  }

  /// ==============================================================
  /// 📩 Android 13+ Notification Permission
  /// ==============================================================
  /// Shows the system dialog once; later calls return the saved answer.
  /// Returns null on platforms without this permission.
  Future<bool?> requestAndroidPermission() async => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()
      ?.requestNotificationsPermission();

  /// ==============================================================
  /// 📢 Show Local Notification
  /// ==============================================================
  /// Shows [push] on its channel. Skipped when it has no title and no body.
  /// The tap brings back [PushNotificationModel.toPayload].
  Future<void> show(PushNotificationModel push) async {
    if (!push.hasContent) {
      AppLogger.debug('⏭️ Empty notification skipped', tag: _tag);
      return;
    }
    final kind = push.channel;

    // ──────────────────────────────────────────────────────────────
    // 📱 ANDROID NOTIFICATION DETAILS
    // ──────────────────────────────────────────────────────────────
    // • Channel ID → must match a channel from createChannels(). The name
    //   here is only used if the channel doesn't exist yet (background
    //   isolate, before the first app launch), so the id stands in for it.
    // • importance / priority → high gives a heads-up pop-up.
    // • BigTextStyle → long messages expand instead of being cut off.
    // • tag → an offer uses `offer_<bookingId>`, so `rideOfferClosed` can
    //   remove it ([removeTagged]).
    final android = AndroidNotificationDetails(
      kind.androidId,
      kind.androidId,
      tag: push.offerNotificationTag,
      importance: kind.importance,
      priority: kind.priority,
      styleInformation: BigTextStyleInformation(
        push.body ?? '',
        contentTitle: push.title,
      ),
    );

    // ──────────────────────────────────────────────────────────────
    // 🍏 iOS NOTIFICATION DETAILS
    // ──────────────────────────────────────────────────────────────
    // • presentAlert / Banner / List → show it even in the foreground.
    // • presentSound → play the default sound.
    // • threadIdentifier → groups the kind in the Notification Center.
    final darwin = DarwinNotificationDetails(
      presentAlert: true,
      presentBanner: true,
      presentList: true,
      presentSound: true,
      // Leave the icon badge alone: it shows the server unread count.
      presentBadge: false,
      threadIdentifier: kind.iosThreadId,
    );

    // ──────────────────────────────────────────────────────────────
    // 🚀 SHOW LOCAL NOTIFICATION
    // ──────────────────────────────────────────────────────────────
    // • id → stable per push, so a repeat replaces instead of stacking.
    // • payload → JSON, parsed back on tap (PushNotificationModel).
    await _plugin.show(
      id: push.localId,
      title: push.title,
      body: push.body,
      notificationDetails: NotificationDetails(android: android, iOS: darwin),
      payload: push.toPayload(),
    );
    AppLogger.debug('📢 Local notification shown (${kind.name})', tag: _tag);
  }

  /// ==============================================================
  /// 🧹 Remove A Notification By Tag
  /// ==============================================================
  /// Removes the notification tagged [tag] if it is still showing:
  /// - Android: every active one with that tag, ours or the one FCM posted
  ///   itself (id 0).
  /// - iOS: the delivered one whose id (APNs collapse id) is [tag].
  /// Never throws: a missing notification is not an error.
  Future<void> removeTagged(String tag) async {
    try {
      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          final active = await _plugin.getActiveNotifications();
          for (final notification in active.where((n) => n.tag == tag)) {
            await _plugin.cancel(id: notification.id ?? 0, tag: tag);
          }
        case TargetPlatform.iOS:
          await _iosChannel.invokeMethod<void>(_removeDelivered, tag);
        default:
          return;
      }
      AppLogger.debug('🧹 Notification removed ($tag)', tag: _tag);
    } on Exception catch (e) {
      AppLogger.warning('❌ Notification not removed', tag: _tag, error: e);
    }
  }

  /// =============================================================
  /// 🔍 Local Notification That Launched The App (terminated state)
  /// =============================================================
  /// Returns the tapped notification's id and payload, or null when the app
  /// wasn't launched from a local notification.
  /// ⚠️ The OS may keep returning the last launch response on later cold
  ///    starts; the caller skips an id it has already handled.
  Future<({int? id, String? payload})?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    final response = details?.notificationResponse;
    if (!(details?.didNotificationLaunchApp ?? false) || response == null) {
      return null;
    }
    return (id: response.id, payload: response.payload);
  }
}

/// =============================================================
/// 🌟 Automatic FCM Notifications
/// =============================================================
/// When FCM sends a **notification payload**:
/// {
///   "notification": { "title": "…", "body": "…" },
///   "data": { "notificationId": "…", "bookingId": "…", "type": "…" }
/// }
///
/// 🔹 Behavior:
/// • Background & terminated → Android and iOS show it themselves
///   (Android on `default_notification_channel_id` from the manifest, or the
///   channel named in `android.notification.channel_id`).
/// • Foreground → see `FcmNotificationService` (`onMessage`).
///
/// ⚠️ **Data-only** messages (no `notification` block) are never shown by the
///    OS: the background handler below shows them as local notifications.
/// =============================================================

/// =============================================================
/// 🌙 Background Message Handler
/// =============================================================
/// Triggered when FCM arrives while the app is **background/terminated**.
/// Must be a **top-level function** annotated with `@pragma('vm:entry-point')`,
/// registered in `bootstrap.dart` with `FirebaseMessaging.onBackgroundMessage`.
///
/// It runs in its own isolate: no DI, no UI, no translations. That's why it
/// lives in this file: it builds its own [LocalNotificationService] here.
/// ❌ Do NOT navigate or touch app state; taps are handled on launch
///    (`getInitialMessage` / [LocalNotificationService.launchPayload]).
///    The one exception, `rideOfferClosed`, is sent to the running app over
///    [LocalNotificationService.backgroundPushPort]. Android runs this in a
///    separate isolate; iOS in the app's own.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Other Firebase services need the app initialized in this isolate too.
  if (Firebase.apps.isEmpty) await Firebase.initializeApp();
  AppLogger.debug(
    '🌙 Background message received: ${message.logSummary}',
    tag: LocalNotificationService._tag,
  );

  final push = PushNotificationModel.fromRemoteMessage(message);

  // 🔕 An offer closed: remove its notification and tell the running app (if
  //    any), so an open offer screen closes. Nothing to show.
  if (push.type == PushNotificationType.rideOfferClosed) {
    if (push.offerNotificationTag case final tag?) {
      final local = LocalNotificationService();
      await local.init();
      await local.removeTagged(tag);
    }
    IsolateNameServer.lookupPortByName(
      LocalNotificationService.backgroundPushPort,
    )?.send(push.toPayload());
    return;
  }

  // ✅ The OS already showed a notification payload.
  if (message.notification != null) return;

  // ✅ Data-only: show it ourselves so the user can still see and tap it.
  // iOS delivers data-only pushes silently and only with content-available.
  if (defaultTargetPlatform != TargetPlatform.android) return;
  final local = LocalNotificationService();
  await local.init();
  await local.show(push);
}
