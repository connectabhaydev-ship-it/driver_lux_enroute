import 'package:flutter/foundation.dart';

import 'app_environment.dart';
import 'env_values.dart';

/// Single source of runtime configuration. Read values only through
/// `EnvironmentConfig.instance` — never hard-code URLs or keys.
final class EnvironmentConfig {
  EnvironmentConfig._(this.environment, this.values);

  static EnvironmentConfig? _instance;

  static EnvironmentConfig get instance =>
      _instance ??
      (throw StateError(
        'EnvironmentConfig.initialize must run before the config is read.',
      ));

  static void initialize({
    required AppEnvironment environment,
    required EnvValues values,
  }) {
    _instance = EnvironmentConfig._(environment, values);
  }

  final AppEnvironment environment;
  final EnvValues values;

  bool get isProduction => environment.isProduction;

  /// Whether the phone field's country picker is enabled. Production is
  /// locked to the default country (United States).
  bool get canChangePhoneCountry => !isProduction;

  /// Test login prefilled on Login (`DEBUG_EMAIL` / `DEBUG_PASSWORD`).
  /// Empty outside debug builds and in production, whatever the env file says.
  String get debugEmail => _debugOnly(values.debugEmail);
  String get debugPassword => _debugOnly(values.debugPassword);

  String _debugOnly(String value) => kDebugMode && !isProduction ? value : '';

  String get appName => values.appName;
  String get apiBaseUrl => values.apiBaseUrl;

  /// Absolute URL of the API [path] (an `ApiEndpoints` value), for screens
  /// that load an endpoint outside Dio (e.g. a static page in a WebView).
  /// Joined as text: `Uri.resolve` would drop a base URL's own path.
  String apiUrl(String path) {
    final base = apiBaseUrl.endsWith('/')
        ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
        : apiBaseUrl;
    return '$base${path.startsWith('/') ? path : '/$path'}';
  }

  /// Numeric App Store ID (`APP_STORE_ID`) for the update prompt's store
  /// link on iOS; empty until the app is listed.
  String get appStoreId => values.appStoreId.trim();

  /// Google Maps Platform key for the running platform
  /// (`GOOGLE_MAPS_API_KEY_ANDROID` / `_IOS`): used by the web APIs in
  /// `GoogleMapsService`. The native map SDKs read their own key from
  /// Gradle / Info.plist.
  String get googleMapsApiKey => defaultTargetPlatform == TargetPlatform.iOS
      ? values.googleMapsApiKeyIos
      : values.googleMapsApiKeyAndroid;

  /// Stripe publishable key (`pk_…`): tokenizes cards on the device before
  /// they are saved (`POST /api/card`).
  String get stripePublishableKey => values.stripePublishableKey;

  /// MQTT broker for realtime chat (`MQTT_HOST`); empty turns realtime off.
  String get mqttHost => values.mqttHost.trim();

  /// `MQTT_PORT`; 1883 when empty or invalid.
  int get mqttPort => int.tryParse(values.mqttPort.trim()) ?? _defaultMqttPort;

  /// `MQTT_USE_TLS`: `mqtts://` when `true`.
  bool get mqttUseTls => values.mqttUseTls.trim().toLowerCase() == 'true';

  /// The broker login shared by every client (`MQTT_USERNAME` /
  /// `MQTT_PASSWORD`); never logged.
  String get mqttUsername => values.mqttUsername;
  String get mqttPassword => values.mqttPassword;

  /// The server's `environment` (`MQTT_TOPIC_ENV`, e.g. `dev`): every topic
  /// starts with `lux/{env}/`; empty turns realtime off.
  String get mqttTopicEnv => values.mqttTopicEnv.trim();

  static const int _defaultMqttPort = 1883;
}
