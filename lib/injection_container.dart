import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import 'config/env/environment_config.dart';
import 'core/design_system/design_system.dart';
import 'core/localization/app_l10n.dart';
import 'core/network/network.dart';
import 'core/services/navigation_service/router.dart';
import 'core/services/services.dart';
import 'core/widgets/dialogs/app_dialog.dart';
import 'core/widgets/universal_image.dart';
import 'features/app_update/inject_app_update.dart';
import 'features/auth/inject_auth.dart';
import 'features/chat/inject_chat.dart';
import 'features/earnings/inject_earnings.dart';
import 'features/history/inject_history.dart';
import 'features/rides/inject_rides.dart';
import 'features/settings/inject_settings.dart';
import 'features/static_pages/inject_static_pages.dart';
import 'generated/assets.gen.dart';

final GetIt getIt = GetIt.instance;

// Shortcuts for the most-used services.
BaseNavigationService get navigationService => getIt<BaseNavigationService>();
BaseAlertService get alertService => getIt<BaseAlertService>();
BaseStorageService get storageService => getIt<BaseStorageService>();
ApiService get apiService => getIt<ApiService>();

/// HydratedBloc storage for app preferences (theme, locale) — survives logout.
/// Feature blocs use the default `HydratedBloc.storage` (cache, cleared on logout).
Storage get preferencesStorage =>
    getIt<Storage>(instanceName: _preferencesStorage);
const String _preferencesStorage = 'preferencesStorage';

/// Separate API client for Google Maps Platform (no auth token).
const String _googleMapsApi = 'googleMapsApi';

/// Null until the authentication feature registers its `AuthService`.
BaseAuthService? get _authServiceOrNull =>
    getIt.isRegistered<BaseAuthService>() ? getIt<BaseAuthService>() : null;

class ServiceLocator {
  /// Init time of each async service, for the startup report.
  final Map<String, Duration> _initTimes = {};

  Future<void> setup({required Storage preferencesStorage}) async {
    // ── Core services ──
    getIt
      ..registerSingleton<Storage>(
        preferencesStorage,
        instanceName: _preferencesStorage,
      )
      ..registerLazySingleton<BaseNavigationService>(NavigationService.new)
      ..registerLazySingleton<BaseAlertService>(ToastAlertService.new)
      ..registerLazySingleton<BaseDialogService>(
        () => AppDialogService(getIt()),
      )
      ..registerSingletonAsync<BaseStorageService>(
        () => _timed(_ServiceLabel.storage, () => HiveStorageService().init()),
      )
      ..registerSingletonAsync<BaseAppInfoService>(
        () => _timed(
          _ServiceLabel.appInfo,
          () => PackageInfoAppInfoService().init(),
        ),
      )
      ..registerSingletonAsync<InternetService>(
        () => _timed(
          _ServiceLabel.internet,
          () => InternetService(
            getIt(),
            reachabilityUrl: EnvironmentConfig.instance.apiBaseUrl,
          ).init(),
        ),
      )
      ..registerLazySingleton<PermissionService>(
        () => PermissionService(getIt()),
      )
      ..registerLazySingleton<ApiService>(_createApiService)
      ..registerLazySingleton<ApiService>(
        _createGoogleMapsApiService,
        instanceName: _googleMapsApi,
      )
      ..registerLazySingleton<BaseLocationService>(
        () => DeviceLocationService(getIt()),
      )
      ..registerLazySingleton<BaseFileUploadService>(
        () => S3FileUploadService(getIt()),
      )
      ..registerLazySingleton<LocalNotificationService>(
        LocalNotificationService.new,
      )
      ..registerLazySingleton<NotificationNavigator>(
        () => NotificationNavigator(
          router,
          () => _authServiceOrNull?.isAuthenticated ?? false,
        ),
      )
      ..registerLazySingleton<BaseAppBadgeService>(AppBadgePlusService.new)
      ..registerLazySingleton<BaseNotificationService>(
        () => FcmNotificationService(
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          getIt(),
          () => _authServiceOrNull?.isAuthenticated ?? false,
        ),
        dispose: (service) => (service as FcmNotificationService).dispose(),
      )
      ..registerLazySingleton<BaseDriverPermissionService>(
        () => AppDriverPermissionService(getIt(), getIt(), getIt(), getIt()),
      )
      ..registerLazySingleton<BaseFilePickerService>(
        () => ImageFilePickerService(getIt(), getIt()),
      )
      ..registerLazySingleton<BaseMapsService>(
        () => GoogleMapsService(getIt(instanceName: _googleMapsApi), getIt()),
      )
      ..registerLazySingleton<BaseRealtimeService>(
        () => MqttRealtimeService(_realtimeConfig(), getIt()),
      )
      ..registerLazySingleton<DriverLocationPublisher>(
        () => DriverLocationPublisher(getIt(), getIt(), getIt(), getIt()),
      )
      ..registerLazySingleton<BaseLocationSharing>(
        getIt.call<DriverLocationPublisher>,
      )
      ..registerLazySingleton<RealtimeConnectionManager>(
        () => RealtimeConnectionManager(getIt(), getIt(), getIt(), getIt()),
        dispose: (manager) => manager.dispose(),
      );

    // ── Features ──
    injectAppUpdate();
    injectAuth();
    injectSettings();
    injectStaticPages();
    injectEarnings();
    injectRides();
    injectHistory();
    injectChat();

    await getIt.allReady();
  }

  /// Broker settings from the env (`MQTT_*`); an empty host turns realtime
  /// off.
  static RealtimeConfig _realtimeConfig() {
    final env = EnvironmentConfig.instance;
    return RealtimeConfig(
      host: env.mqttHost,
      port: env.mqttPort,
      topicEnv: env.mqttTopicEnv,
      useTls: env.mqttUseTls,
      username: env.mqttUsername,
      password: env.mqttPassword,
    );
  }

  /// Logs one line per core service (tag `Startup`): ✓ ready (implementation ·
  /// detail · init time), ○ registered but created on first use, – not
  /// registered. Never logs env values or secrets. Silent in release builds
  /// (see `ConsoleLoggerService`).
  void logStatus({Duration? startupTime}) {
    final lines = [
      _line<BaseNavigationService>(_ServiceLabel.navigation, lazy: true),
      _line<BaseAlertService>(_ServiceLabel.alerts, lazy: true),
      _line<BaseStorageService>(_ServiceLabel.storage),
      _line<BaseAppInfoService>(
        _ServiceLabel.appInfo,
        detail: (s) => 'v${s.version}',
      ),
      _line<InternetService>(
        _ServiceLabel.internet,
        detail: (s) => s.isConnected ? 'online' : 'offline',
      ),
      _line<PermissionService>(_ServiceLabel.permissions, lazy: true),
      _line<ApiService>(_ServiceLabel.api, lazy: true),
      _line<BaseLocationService>(_ServiceLabel.location, lazy: true),
      _line<BaseMapsService>(_ServiceLabel.maps, lazy: true),
      _line<BaseFilePickerService>(_ServiceLabel.filePicker, lazy: true),
      _line<BaseFileUploadService>(_ServiceLabel.fileUpload, lazy: true),
      _line<BaseNotificationService>(_ServiceLabel.notifications, lazy: true),
      _line<BaseDriverPermissionService>(
        _ServiceLabel.driverPermissions,
        lazy: true,
      ),
      _line<BaseAppBadgeService>(_ServiceLabel.badge, lazy: true),
      _line<BaseRealtimeService>(
        _ServiceLabel.realtime,
        lazy: true,
        detail: (s) => !s.isEnabled
            ? 'off (no broker)'
            : s.isConnected
            ? 'connected'
            : 'connecting',
      ),
      _line<DriverLocationPublisher>(
        _ServiceLabel.locationSharing,
        lazy: true,
        detail: (s) => s.isRunning ? 'sharing' : 'idle',
      ),
      _line<BaseAuthService>(
        _ServiceLabel.auth,
        detail: (s) => s.isAuthenticated ? 'signed in' : 'signed out',
      ),
      _line<Storage>(
        _ServiceLabel.preferences,
        instanceName: _preferencesStorage,
      ),
    ];
    final total = startupTime == null
        ? ''
        : ' in ${startupTime.inMilliseconds} ms';
    AppLogger.info(
      'Services ready$total\n${lines.join('\n')}',
      tag: _ServiceLabel.tag,
    );
  }

  String _line<T extends Object>(
    String label, {
    bool lazy = false,
    String? instanceName,
    String Function(T service)? detail,
  }) {
    if (!getIt.isRegistered<T>(instanceName: instanceName)) {
      return '  – $label: not registered';
    }
    if (lazy && !_isCreated<T>(instanceName)) {
      return '  ○ $label: registered, created on first use';
    }
    final service = getIt<T>(instanceName: instanceName);
    final time = _initTimes[label];
    final parts = [
      service.runtimeType.toString(),
      if (detail != null) detail(service),
      if (time != null) '${time.inMilliseconds} ms',
    ];
    return '  ✓ $label: ${parts.join(' · ')}';
  }

  /// False only for a lazy singleton not created yet. A service registered
  /// another way (eager, by a feature or a test) counts as created.
  bool _isCreated<T extends Object>(String? instanceName) {
    try {
      return getIt.checkLazySingletonInstanceExists<T>(
        instanceName: instanceName,
      );
    } on StateError {
      return true;
    }
  }

  /// Runs an async service init, records its duration, and logs which
  /// service failed before rethrowing (startup then fails loudly).
  Future<T> _timed<T>(String label, Future<T> Function() init) async {
    final stopwatch = Stopwatch()..start();
    try {
      return await init();
    } on Object catch (e, s) {
      AppLogger.error(
        '$label failed to start',
        tag: _ServiceLabel.tag,
        error: e,
        stackTrace: s,
      );
      rethrow;
    } finally {
      _initTimes[label] = stopwatch.elapsed;
    }
  }

  /// Interceptor chain, run in this order on every request:
  /// 1. connectivity  – fail fast when offline
  /// 2. auth token    – add `Authorization: <token>`
  /// 3. unauthorized  – on 401: refresh token + retry, else sign out
  /// 4. logging       – last, so it logs the final request
  /// Add a new interceptor in `core/network/interceptors/` and insert it here.
  static ApiService _createApiService() {
    final dio = Dio();
    final authToken = AuthTokenInterceptor(
      token: () => _authServiceOrNull?.token,
    );
    return DioApiService(
      dio: dio,
      interceptors: [
        ConnectivityInterceptor(
          isConnected: () => getIt<InternetService>().isConnected,
        ),
        authToken,
        UnauthorizedInterceptor(
          dio: dio,
          authService: () => _authServiceOrNull,
          // Stop sharing location and realtime before the session is cleared.
          onSessionEnding: () async {
            await getIt<DriverLocationPublisher>().stop();
            await getIt<BaseRealtimeService>().disconnect();
          },
          // The server's 401 text is technical: always show the readable one.
          onSessionExpired: (_) {
            authToken.cancelInFlight();
            unawaited(_showSessionEndedDialog());
          },
        ),
        LoggingInterceptor(),
      ],
    );
  }

  /// Tells the user why they were signed out (e.g. signed in elsewhere).
  /// Waits a frame so the redirect to sign-in lands first and doesn't drop
  /// the dialog.
  static Future<void> _showSessionEndedDialog() async {
    await WidgetsBinding.instance.endOfFrame;
    final l10n = appL10n;
    await getIt<BaseDialogService>().confirm(
      illustration: UniversalImage(
        path: Assets.images.accountLoggedOut.path,
        width: AppSizes.dialogIllustration,
      ),
      title: l10n.kSessionEndedTitle,
      message: l10n.kSessionEndedMessage,
      confirmLabel: l10n.kLogInAgain,
      tone: AppDialogTone.neutral,
    );
  }

  /// Google Maps Platform client: connectivity + logging only. No auth token
  /// or 401 handling, so our session never reaches Google; the API key is
  /// masked in logs.
  static ApiService _createGoogleMapsApiService() => DioApiService(
    interceptors: [
      ConnectivityInterceptor(
        isConnected: () => getIt<InternetService>().isConnected,
      ),
      LoggingInterceptor(),
    ],
  );
}

/// Names used in the startup report.
@immutable
abstract final class _ServiceLabel {
  const _ServiceLabel._();

  static const String tag = 'Startup';
  static const String navigation = 'Navigation';
  static const String alerts = 'Alerts';
  static const String storage = 'Storage';
  static const String appInfo = 'App info';
  static const String internet = 'Internet';
  static const String permissions = 'Permissions';
  static const String api = 'API client';
  static const String location = 'Location';
  static const String maps = 'Maps';
  static const String filePicker = 'File picker';
  static const String fileUpload = 'File upload';
  static const String notifications = 'Notifications';
  static const String driverPermissions = 'Driver permissions';
  static const String badge = 'App badge';
  static const String realtime = 'Realtime (MQTT)';
  static const String locationSharing = 'Location sharing';
  static const String auth = 'Auth';
  static const String preferences = 'Preferences cache';
}
