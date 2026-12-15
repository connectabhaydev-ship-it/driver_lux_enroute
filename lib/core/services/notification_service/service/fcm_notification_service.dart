import 'dart:async';
import 'dart:isolate';
import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../../../constants/app_constants.dart';
import '../../../constants/key_constants.dart';
import '../../../enums/driver_permission.dart';
import '../../../enums/permission_access.dart';
import '../../../enums/push_notification_type.dart';
import '../../../localization/app_l10n.dart';
import '../../../network/constants/api_endpoints.dart';
import '../../../network/dio/api_service.dart';
import '../../logger_service/logger_service.dart';
import '../../permission_service.dart';
import '../../storage_service/base_storage_service.dart';
import '../model/push_notification_model.dart';
import '../navigator/notification_navigator.dart';
import 'base_notification_service.dart';
import 'local_notification_service.dart';

/// Firebase Cloud Messaging: permission, token, and the three app states.
///
/// | App state  | Push arrives                | User taps it            |
/// |------------|-----------------------------|-------------------------|
/// | Foreground | `onMessage` → shown by us   | local tap / iOS opened  |
/// | Background | shown by the OS             | `onMessageOpenedApp`    |
/// | Terminated | shown by the OS             | `getInitialMessage`     |
///
/// Data-only pushes in the background: `firebaseMessagingBackgroundHandler`;
/// it hands `rideOfferClosed` back to the running app ([_listenToBackground]).
class FcmNotificationService implements BaseNotificationService {
  FcmNotificationService(
    this._local,
    this._navigator,
    this._storage,
    this._api,
    this._permissionService,
    this._isSignedIn,
  );

  final LocalNotificationService _local;
  final NotificationNavigator _navigator;
  final BaseStorageService _storage;
  final ApiService _api;
  final PermissionService _permissionService;

  /// Whether a session is active: a refreshed token is sent only then
  /// (login sends it otherwise).
  final bool Function() _isSignedIn;

  static const String _tag = 'Notifications';

  /// The running / finished [init]; reset when it fails so it can retry.
  Future<bool>? _initFuture;

  /// The open permission request, so concurrent callers share one dialog.
  Future<void>? _permissionRequest;
  String? _token;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onOpenedSub;
  StreamSubscription<String>? _tokenRefreshSub;

  /// Receives pushes from the background handler while the app runs.
  ReceivePort? _backgroundPort;

  /// Pushes already published, so a repeat (FCM resend, or the tap on a
  /// push received in the foreground) is handled once.
  final Set<String> _shownIds = {};

  final StreamController<PushNotificationModel> _pushes =
      StreamController<PushNotificationModel>.broadcast();

  @override
  Stream<PushNotificationModel> get pushes => _pushes.stream;

  String? _openConversationId;

  @override
  void setOpenConversation(String? conversationId) =>
      _openConversationId = conversationId;

  /// Firebase is initialized in `bootstrap.dart`; without a config file for
  /// the flavor it isn't, and push notifications stay off.
  bool get _firebaseReady => Firebase.apps.isNotEmpty;

  /// =============================================================
  /// 🚀 Initialize Firebase Cloud Messaging (FCM)
  /// =============================================================
  /// Runs at startup and asks for **no** permission: the dialog belongs
  /// where notifications matter ([requestPermission], from the dashboard),
  /// not over the splash or sign-in screens. Without permission, messages
  /// still arrive; they just aren't shown.
  @override
  Future<void> init() => _initOnce().then((_) {});

  /// True once FCM is set up; false when Firebase is off or setup failed.
  Future<bool> _initOnce() => _initFuture ??= _init();

  Future<bool> _init() async {
    if (!_firebaseReady) {
      AppLogger.warning('⚠️ Firebase not initialized: push is off', tag: _tag);
      return false;
    }
    AppLogger.debug('🚀 Init FCM started', tag: _tag);
    try {
      await _initLocalNotifications(); // 1️⃣ Channels + local tap handling
      await _configureIosForeground(); // 2️⃣ iOS foreground presentation
      _listenForTokenRefresh(); // 3️⃣ Keep the token current
      _onMessage(); // 4️⃣ Foreground messages
      _listenToBackground(); // 4️⃣➕ Background pushes for the running app
      _onMessageOpenedApp(); // 5️⃣ Taps while in background
      await _processInitialMessage(); // 6️⃣ Tap that launched the app
      AppLogger.debug('✅ Init FCM done', tag: _tag);
      return true;
    } on Object catch (error, stackTrace) {
      _initFuture = null; // Let a later call retry.
      AppLogger.error(
        '❌ Init FCM failed',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      return false;
    }
  }

  /// ==============================================================
  /// 🛠️ Local Notifications Initialization
  /// ==============================================================
  /// Android needs its channels before the first notification. Taps on a
  /// local notification (shown by [_onMessage]) come back here.
  Future<void> _initLocalNotifications() async {
    await _local.init(onTap: _openPayload);
    await _local.createChannels(appL10n);
  }

  /// ==============================================================
  /// 📢 Configure iOS Foreground Notification Presentation
  /// ==============================================================
  /// Tells iOS to show the system banner (alert, sound) even when the app is
  /// open, so no local notification is needed there. The icon badge is left
  /// alone: in the app it shows the server count (`BaseAppBadgeService`),
  /// never a push's `aps.badge`, which may be older. Taps on that
  /// banner arrive through `onMessageOpenedApp`.
  Future<void> _configureIosForeground() =>
      FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(
        alert: true,
        badge: false,
        sound: true,
      );

  /// ==============================================================
  /// 📩 Request Notification Permissions
  /// ==============================================================
  /// Called where notifications are needed (dashboard), after [init].
  /// The system dialog shows only once; later calls return the saved
  /// answer. Refused for good before this call, the settings are offered
  /// instead; a refusal just now gets no second dialog.
  @override
  Future<void> requestPermission() async {
    if (!await _initOnce()) return;
    // Concurrent callers share one request, so only one dialog shows.
    return _permissionRequest ??= _requestPermission()
        .onError<Object>(
          (error, stackTrace) => AppLogger.warning(
            '❌ Permission request failed',
            tag: _tag,
            error: error,
            stackTrace: stackTrace,
          ),
        )
        .whenComplete(() => _permissionRequest = null);
  }

  @override
  Future<PermissionAccess> access() => _readAccess(
    () async => (await FirebaseMessaging.instance.getNotificationSettings())
        .authorizationStatus,
  );

  @override
  Future<PermissionAccess> prompt() => _readAccess(() async {
    final status = (await _askSystem()).authorizationStatus;
    if (_accessOf(status).isGranted) await deviceToken();
    return status;
  });

  Future<PermissionAccess> _readAccess(
    Future<AuthorizationStatus> Function() read,
  ) async {
    if (!await _initOnce()) return PermissionAccess.granted;
    try {
      return _accessOf(await read());
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        '❌ Permission check failed',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      return PermissionAccess.askable;
    }
  }

  /// iOS prompts once, so a refusal is final; Android may prompt again.
  static PermissionAccess _accessOf(AuthorizationStatus status) =>
      switch (status) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional => PermissionAccess.granted,
        AuthorizationStatus.notDetermined => PermissionAccess.askable,
        AuthorizationStatus.denied =>
          defaultTargetPlatform == TargetPlatform.iOS
              ? PermissionAccess.blocked
              : PermissionAccess.askable,
        AuthorizationStatus.deniedPermanently => PermissionAccess.blocked,
      };

  /// The system prompt, when it can still show; the current answer.
  /// Covers iOS and Android 13+ (older Android has no prompt); asking through
  /// another plugin too would prompt twice.
  Future<NotificationSettings> _askSystem() =>
      FirebaseMessaging.instance.requestPermission(
        /// 🔔 Show banners / alerts.
        alert: true,

        /// 🔴 Badge number on the app icon.
        badge: true,

        /// 🔊 Play a sound.
        sound: true,

        /// 🟡 OFF → ask for full permission (no quiet trial delivery).
        provisional: false,

        /// 🚨 OFF → respect Silent / Do Not Disturb (needs Apple approval).
        criticalAlert: false,
      );

  Future<void> _requestPermission() async {
    // Refused for good earlier: only the settings can turn them on.
    if (await access() == PermissionAccess.blocked) return _offerSettings();
    final settings = await _askSystem();

    /// Performing actions based on the authorization status.
    switch (settings.authorizationStatus) {
      case AuthorizationStatus.authorized:
        AppLogger.debug('🟢 [Authorized] Notifications allowed', tag: _tag);
        await deviceToken();
      case AuthorizationStatus.provisional:
        AppLogger.debug('🟡 [Provisional] Delivered quietly', tag: _tag);
        await deviceToken();
      case AuthorizationStatus.notDetermined:
        AppLogger.debug('⚪ [Not determined] Not asked yet', tag: _tag);
      case AuthorizationStatus.denied:
      case AuthorizationStatus.deniedPermanently:
        AppLogger.info('🔴 [Denied] Notifications turned off', tag: _tag);
    }
  }

  /// "Open Settings" dialog; back from the settings, fetches the token if
  /// the driver turned notifications on there.
  Future<void> _offerSettings() async {
    if (!await _permissionService.showOpenSettingsDialog(
      title: DriverPermission.notifications.title(appL10n),
      message: DriverPermission.notifications.settingsMessage(appL10n),
    )) {
      return;
    }
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      await deviceToken();
    }
  }

  /// ==============================================================
  /// 🔑 Get the Current FCM Token
  /// ==============================================================
  /// Cached after the first call. The token is logged in debug builds only
  /// (to test pushes from the Firebase console), never in release.
  @override
  Future<String?> deviceToken() async {
    if (_token != null) return _token;
    if (!_firebaseReady) return null;
    try {
      await _waitForApnsToken();
      // `register()` + `onRegistered` replace this, but they return the
      // Firebase Installation ID; the API expects the FCM registration token.
      // ignore: deprecated_member_use
      _token = await FirebaseMessaging.instance.getToken();
      _logToken(_token == null ? '⚠️ No FCM token' : '📱 FCM token ready');
      return _token;
    } on Object catch (error, stackTrace) {
      AppLogger.warning(
        '❌ Error fetching FCM token',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      );
      return null;
    }
  }

  /// Logs [message] and, in debug builds only, the token value.
  void _logToken(String message) => AppLogger.debug(
    kDebugMode && _token != null ? '$message: $_token' : message,
    tag: _tag,
  );

  /// 🍏 iOS: the FCM token exists only after APNs gives the device token,
  /// which can take a moment after launch. Waits briefly for it.
  Future<void> _waitForApnsToken() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
    for (var i = 0; i < AppConstants.apnsTokenAttempts; i++) {
      if (await FirebaseMessaging.instance.getAPNSToken() != null) return;
      await Future<void>.delayed(AppConstants.apnsTokenRetryDelay);
    }
    AppLogger.warning('⚠️ APNs token missing: FCM token may fail', tag: _tag);
  }

  /// ==============================================================
  /// ♻️ Listen for Token Refresh
  /// ==============================================================
  void _listenForTokenRefresh() {
    // Registration token, not FID: see [deviceToken].
    // ignore: deprecated_member_use
    _tokenRefreshSub ??= FirebaseMessaging.instance.onTokenRefresh.listen(
      (token) {
        _token = token;
        _logToken('🔄 FCM token refreshed');
        unawaited(_sendToken(token));
      },
      onError: (Object error, StackTrace stackTrace) => AppLogger.warning(
        '❌ Token refresh error',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  /// `PUT /api/driver` with the new `deviceToken`, so pushes keep reaching
  /// this phone. Signed out: login sends it. A failure is retried by the
  /// next refresh or login.
  Future<void> _sendToken(String token) async {
    if (!_isSignedIn()) return;
    try {
      await _api.putApiService(
        url: ApiEndpoints.updateProfile,
        body: {'deviceToken': token},
      );
      AppLogger.debug('🔄 Device token sent', tag: _tag);
    } on Object catch (e) {
      AppLogger.warning('❌ Device token not sent', tag: _tag, error: e);
    }
  }

  /// Adds [push] to [pushes] once; false when it was already published.
  bool _publish(PushNotificationModel push) {
    if (!_shownIds.add(push.dedupeId)) return false;
    _pushes.add(push);
    return true;
  }

  /// A tapped push: published (screens update the data it's about, unless
  /// it already arrived in the foreground), then its screen opens.
  void _openTapped(PushNotificationModel push) {
    _publish(push);
    _navigator.open(push);
  }

  /// ==============================================================
  /// 🔔 Foreground Message Listener
  /// ==============================================================
  /// Platform-specific behavior:
  /// - Android: FCM does NOT show notifications while the app is in the
  ///            foreground, so a local notification is shown instead.
  /// - iOS: the system banner shows by itself
  ///        ([_configureIosForeground]); showing one here would duplicate it.
  void _onMessage() {
    _onMessageSub ??= FirebaseMessaging.onMessage.listen(
      (message) async {
        AppLogger.debug(
          '📩 Foreground message received: ${message.logSummary}',
          tag: _tag,
        );
        final push = PushNotificationModel.fromRemoteMessage(message);

        // 🔁 FCM can deliver the same message twice: show it once.
        if (!_publish(push)) return;

        // 🔕 An offer closed: its notification goes too. Silent, nothing to
        //    show.
        if (push.type == PushNotificationType.rideOfferClosed) {
          if (push.offerNotificationTag case final tag?) {
            await _local.removeTagged(tag);
          }
          return;
        }

        // The chat it's about is open: the message is already on screen.
        final inOpenChat =
            push.type == PushNotificationType.newMessage &&
            push.conversationId != null &&
            push.conversationId == _openConversationId;
        if (defaultTargetPlatform == TargetPlatform.android && !inOpenChat) {
          await _local.show(push);
        }
      },
      onError: (Object error, StackTrace stackTrace) => AppLogger.warning(
        '❌ onMessage error',
        tag: _tag,
        error: error,
        stackTrace: stackTrace,
      ),
    );
  }

  /// ==============================================================
  /// 🌙 Pushes Handled By The Background Handler
  /// ==============================================================
  /// In the background (app still running), FCM sends data pushes to
  /// `firebaseMessagingBackgroundHandler`, not `onMessage`. It passes
  /// `rideOfferClosed` on here (as [PushNotificationModel.toPayload]), so an
  /// open offer screen closes too.
  void _listenToBackground() {
    if (_backgroundPort != null) return;
    final port = ReceivePort();
    const name = LocalNotificationService.backgroundPushPort;
    // A port left by an earlier run (hot restart) would never answer.
    IsolateNameServer.removePortNameMapping(name);
    IsolateNameServer.registerPortWithName(port.sendPort, name);
    _backgroundPort = port;
    port.listen((payload) {
      if (payload is! String) return;
      final push = PushNotificationModel.fromPayload(payload);
      if (push == null) return;
      AppLogger.debug('🌙 Background push: ${push.type.name}', tag: _tag);
      _publish(push);
    });
  }

  /// =============================================================
  /// 🚀 Handle FCM Notification Tap (App in Background)
  /// =============================================================
  /// For FCM notifications:
  /// - Foreground → `onMessage` (+ local tap on Android)
  /// - Background → `onMessageOpenedApp` (here)
  /// - Terminated → `getInitialMessage` ([_processInitialMessage])
  void _onMessageOpenedApp() {
    _onOpenedSub ??= FirebaseMessaging.onMessageOpenedApp.listen((message) {
      AppLogger.debug(
        '📬 Notification tapped (background): ${message.logSummary}',
        tag: _tag,
      );
      _openTapped(PushNotificationModel.fromRemoteMessage(message));
    });
  }

  /// =============================================================
  /// 🔍 Check for Initial Message (App Launched via Notification)
  /// =============================================================
  /// Checks whether a tap launched the app from the terminated state.
  Future<void> _processInitialMessage() async {
    // 1️⃣ Launched by an FCM notification (shown by the OS).
    final message = await FirebaseMessaging.instance.getInitialMessage();
    if (message != null) {
      AppLogger.debug(
        '📬 App opened via notification (FCM): ${message.logSummary}',
        tag: _tag,
      );
      _openTapped(PushNotificationModel.fromRemoteMessage(message));
      return; // Done, no need to check local notifications.
    }

    // 2️⃣ Launched by a local notification (shown by us).
    // ⚠️ On a later cold start the plugin may return the same launch again,
    //    even though nothing was tapped. The handled id is saved, and a
    //    launch with that id is skipped.
    final launch = await _local.launchPayload();
    if (launch == null) return;
    final launchId = launch.id?.toString();
    final lastId = _storage.getString(KeyConstants.lastOpenedNotificationId);
    if (launchId != null && launchId == lastId) {
      AppLogger.debug('⏭️ Launch notification already handled', tag: _tag);
      return;
    }
    if (launchId != null) {
      await _storage.setString(KeyConstants.lastOpenedNotificationId, launchId);
    }
    AppLogger.debug('📬 App opened via notification (local)', tag: _tag);
    _openPayload(launch.payload);
  }

  /// Cancels the listeners (GetIt calls it on reset); [init] can run again.
  /// [pushes] stays open: screens may still be listening.
  Future<void> dispose() async {
    await _onMessageSub?.cancel();
    await _onOpenedSub?.cancel();
    await _tokenRefreshSub?.cancel();
    _backgroundPort?.close();
    if (_backgroundPort != null) {
      IsolateNameServer.removePortNameMapping(
        LocalNotificationService.backgroundPushPort,
      );
    }
    _backgroundPort = null;
    _onMessageSub = null;
    _onOpenedSub = null;
    _tokenRefreshSub = null;
    _initFuture = null;
  }

  /// Opens the screen for a tapped local notification's [payload].
  void _openPayload(String? payload) {
    final push = PushNotificationModel.fromPayload(payload);
    if (push == null) {
      AppLogger.debug('📬 No payload, skipping navigation', tag: _tag);
      return;
    }
    _openTapped(push);
  }
}
