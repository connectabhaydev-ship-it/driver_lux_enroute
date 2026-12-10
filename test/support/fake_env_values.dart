import 'package:driver_lux_enroute/config/env/env_values.dart';

/// Test double for [EnvValues]; use with `EnvironmentConfig.initialize`.
class FakeEnvValues implements EnvValues {
  const FakeEnvValues({
    this.appName = 'Lux Enroute Test',
    this.apiBaseUrl = 'https://test.invalid',
    this.termsUrl = 'https://test.invalid/terms',
    this.privacyUrl = 'https://test.invalid/privacy',
    this.debugEmail = '',
    this.debugPassword = '',
    this.googleMapsApiKeyAndroid = '',
    this.googleMapsApiKeyIos = '',
    this.stripePublishableKey = '',
    this.mqttHost = '',
    this.mqttPort = '',
    this.mqttUseTls = '',
    this.mqttUsername = '',
    this.mqttPassword = '',
    this.mqttTopicEnv = '',
    this.appStoreId = '',
  });

  @override
  final String appName;

  @override
  final String apiBaseUrl;

  @override
  final String termsUrl;

  @override
  final String privacyUrl;

  @override
  final String debugEmail;

  @override
  final String debugPassword;

  @override
  final String googleMapsApiKeyAndroid;

  @override
  final String googleMapsApiKeyIos;

  @override
  final String stripePublishableKey;

  @override
  final String mqttHost;

  @override
  final String mqttPort;

  @override
  final String mqttUseTls;

  @override
  final String mqttUsername;

  @override
  final String mqttPassword;

  @override
  final String mqttTopicEnv;

  @override
  final String appStoreId;
}
