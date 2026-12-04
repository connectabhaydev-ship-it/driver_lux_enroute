import 'package:envied/envied.dart';

import 'env_keys.dart';
import 'env_values.dart';

part 'env_development.g.dart';

@Envied(path: 'env/.env.development', obfuscate: true)
final class EnvDevelopment implements EnvValues {
  const EnvDevelopment();

  @EnviedField(varName: EnvKeys.appName)
  static final String _appName = _EnvDevelopment._appName;

  @EnviedField(varName: EnvKeys.apiBaseUrl)
  static final String _apiBaseUrl = _EnvDevelopment._apiBaseUrl;

  @EnviedField(varName: EnvKeys.termsUrl)
  static final String _termsUrl = _EnvDevelopment._termsUrl;

  @EnviedField(varName: EnvKeys.privacyUrl)
  static final String _privacyUrl = _EnvDevelopment._privacyUrl;

  @EnviedField(varName: EnvKeys.debugEmail)
  static final String _debugEmail = _EnvDevelopment._debugEmail;

  @EnviedField(varName: EnvKeys.debugPassword)
  static final String _debugPassword = _EnvDevelopment._debugPassword;

  @EnviedField(varName: EnvKeys.googleMapsApiKeyAndroid)
  static final String _googleMapsApiKeyAndroid =
      _EnvDevelopment._googleMapsApiKeyAndroid;

  @EnviedField(varName: EnvKeys.googleMapsApiKeyIos)
  static final String _googleMapsApiKeyIos =
      _EnvDevelopment._googleMapsApiKeyIos;

  @EnviedField(varName: EnvKeys.stripePublishableKey)
  static final String _stripePublishableKey =
      _EnvDevelopment._stripePublishableKey;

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
}
