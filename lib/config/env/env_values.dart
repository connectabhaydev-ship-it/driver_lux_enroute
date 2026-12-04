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
}
