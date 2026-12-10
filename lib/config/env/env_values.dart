/// Contract every flavor's generated env class implements.
abstract interface class EnvValues {
  String get appName;
  String get apiBaseUrl;
  String get termsUrl;
  String get privacyUrl;
  String get debugEmail;
  String get debugPassword;
  String get googleMapsApiKeyAndroid;
  String get googleMapsApiKeyIos;
  String get stripePublishableKey;
  String get mqttHost;
  String get mqttPort;
  String get mqttUseTls;
  String get mqttUsername;
  String get mqttPassword;
  String get mqttTopicEnv;
  String get appStoreId;
}
