import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:hive_ce/hive.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';

import '../config/env/env.dart';
import '../core/constants/constants.dart';
import '../core/design_system/design_system.dart';
import '../core/global/global.dart';
import '../core/services/logger_service/logger_service.dart';
import '../core/services/notification_service/notification_service.dart';
import '../core/services/realtime_service/realtime_service.dart';
import '../core/utils/utils.dart';
import '../injection_container.dart';
import 'app.dart';

/// Shared startup for every flavor. Entry points (`main_<flavor>.dart`) only
/// call this; put Firebase, DI and other init here, never in an entry point.
Future<void> bootstrap(AppEnvironment environment, EnvValues values) async {
  final startup = Stopwatch()..start();
  WidgetsFlutterBinding.ensureInitialized();
  // Decodes while the init below runs; never awaited, so launch isn't delayed.
  unawaited(UiUtils.precacheAssets(PrecacheAssets.paths));
  // Edge to edge: transparent status and navigation bars app-wide.
  unawaited(AppSystemUi.apply());
  _ensureNativeFlavorMatches(environment);
  EnvironmentConfig.initialize(environment: environment, values: values);
  _registerGlobalErrorHandlers();
  AppLogger.info('App flavor: ${environment.name}', tag: 'Bootstrap');

  Bloc.observer = AppBlocObserver();

  final preferencesStorage = await _initLocalStorage();

  await _initFirebase();

  final serviceLocator = ServiceLocator();
  await serviceLocator.setup(preferencesStorage: preferencesStorage);
  serviceLocator.logStatus(startupTime: startup.elapsed);

  runApp(const App());

  // After runApp: it may open the screen of the notification that launched
  // the app. Permission is asked on the dashboard, not here. Never throws.
  unawaited(getIt<BaseNotificationService>().init());

  // Realtime (chat): connects while signed in, follows the app lifecycle.
  getIt<RealtimeConnectionManager>().start();
}

/// =============================================================
/// 🔥 Firebase (push notifications)
/// =============================================================
/// Reads the flavor's config: Android
/// `android/app/src/<flavor>/google-services.json`, iOS
/// `ios/config/<flavor>/GoogleService-Info.plist` (copied into the app by a
/// build phase). Without one, Firebase stays off
/// and the app runs without push notifications.
Future<void> _initFirebase() async {
  if (kIsWeb) return;
  try {
    await Firebase.initializeApp();
    // 🌙 Must be registered before runApp, with a top-level function.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } on Object catch (error, stackTrace) {
    AppLogger.warning(
      'Firebase not configured for this flavor: push notifications are off',
      tag: 'Bootstrap',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Local storage, all under app support (not Documents, which iOS can expose
/// in the Files app):
/// - Hive: `HiveStorageService`'s local box.
/// - HydratedBloc **cache** (default `HydratedBloc.storage`): feature blocs'
///   screen data — instant offline-first restore; cleared on logout.
/// - HydratedBloc **preferences**: theme / locale cubits; survives logout.
///   Returned so DI can register it.
Future<Storage> _initLocalStorage() async {
  if (kIsWeb) {
    final storage = await HydratedStorage.build(
      storageDirectory: HydratedStorageDirectory.web,
    );
    HydratedBloc.storage = storage;
    return storage;
  }
  final root = (await getApplicationSupportDirectory()).path;
  Hive.init('$root/${KeyConstants.hiveFolder}');
  HydratedBloc.storage = await HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      '$root/${KeyConstants.hydratedCacheFolder}',
    ),
  );
  return HydratedStorage.build(
    storageDirectory: HydratedStorageDirectory(
      '$root/${KeyConstants.hydratedPreferencesFolder}',
    ),
  );
}

/// Routes uncaught framework and async errors to [AppLogger].
/// Add a crash-reporting backend via `AppLogger.init([...])` before this.
void _registerGlobalErrorHandlers() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.error(
      'Flutter error: ${details.exceptionAsString()}',
      tag: 'Bootstrap',
      error: details.exception,
      stackTrace: details.stack,
    );
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.error(
      'Uncaught error',
      tag: 'Bootstrap',
      error: error,
      stackTrace: stack,
    );
    return true;
  };
}

void _ensureNativeFlavorMatches(AppEnvironment environment) {
  const nativeFlavor = appFlavor;
  if (nativeFlavor == null || nativeFlavor == environment.name) return;
  throw StateError(
    'Native flavor "$nativeFlavor" was built with the ${environment.name} '
    'entry point. Run with --flavor ${environment.name} '
    '-t lib/main_${environment.name}.dart or switch both together.',
  );
}
