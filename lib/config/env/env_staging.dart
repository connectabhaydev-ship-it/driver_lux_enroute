import 'package:envied/envied.dart';

import 'env_keys.dart';
import 'env_values.dart';

part 'env_staging.g.dart';

@Envied(path: 'env/.env.staging', obfuscate: true)
final class EnvStaging implements EnvValues {
  const EnvStaging();

  @EnviedField(varName: EnvKeys.appName)
  static final String _appName = _EnvStaging._appName;

  @EnviedField(varName: EnvKeys.apiBaseUrl)
  static final String _apiBaseUrl = _EnvStaging._apiBaseUrl;

  @EnviedField(varName: EnvKeys.termsUrl)
  static final String _termsUrl = _EnvStaging._termsUrl;

  @EnviedField(varName: EnvKeys.privacyUrl)
  static final String _privacyUrl = _EnvStaging._privacyUrl;

  @EnviedField(varName: EnvKeys.debugEmail)
  static final String _debugEmail = _EnvStaging._debugEmail;

  @EnviedField(varName: EnvKeys.debugPassword)
  static final String _debugPassword = _EnvStaging._debugPassword;

  @EnviedField(varName: EnvKeys.googleMapsApiKeyAndroid)
  static final String _googleMapsApiKeyAndroid =
      _EnvStaging._googleMapsApiKeyAndroid;

  @EnviedField(varName: EnvKeys.googleMapsApiKeyIos)
  static final String _googleMapsApiKeyIos = _EnvStaging._googleMapsApiKeyIos;

  @EnviedField(varName: EnvKeys.stripePublishableKey)
  static final String _stripePublishableKey = _EnvStaging._stripePublishableKey;

  @EnviedField(varName: EnvKeys.mqttHost)
  static final String _mqttHost = _EnvStaging._mqttHost;

  @EnviedField(varName: EnvKeys.mqttPort)
  static final String _mqttPort = _EnvStaging._mqttPort;

  @EnviedField(varName: EnvKeys.mqttUseTls)
  static final String _mqttUseTls = _EnvStaging._mqttUseTls;

  @EnviedField(varName: EnvKeys.mqttUsername)
  static final String _mqttUsername = _EnvStaging._mqttUsername;

  @EnviedField(varName: EnvKeys.mqttPassword)
  static final String _mqttPassword = _EnvStaging._mqttPassword;

  @EnviedField(varName: EnvKeys.mqttTopicEnv)
  static final String _mqttTopicEnv = _EnvStaging._mqttTopicEnv;

  @EnviedField(varName: EnvKeys.appStoreId, defaultValue: '')
  static final String _appStoreId = _EnvStaging._appStoreId;

  @override
  String get appName => _appName;

  @override
  String get apiBaseUrl => _apiBaseUrl;

  @override
  String get termsUrl => _termsUrl;

  @override
  String get privacyUrl => _privacyUrl;

  @override
  String get debugEmail => _debugEmail;

  @override
  String get debugPassword => _debugPassword;

  @override
  String get googleMapsApiKeyAndroid => _googleMapsApiKeyAndroid;

  @override
  String get googleMapsApiKeyIos => _googleMapsApiKeyIos;

  @override
  String get stripePublishableKey => _stripePublishableKey;

  @override
  String get mqttHost => _mqttHost;

  @override
  String get mqttPort => _mqttPort;

  @override
  String get mqttUseTls => _mqttUseTls;

  @override
  String get mqttUsername => _mqttUsername;

  @override
  String get mqttPassword => _mqttPassword;

  @override
  String get mqttTopicEnv => _mqttTopicEnv;

  @override
  String get appStoreId => _appStoreId;
}
