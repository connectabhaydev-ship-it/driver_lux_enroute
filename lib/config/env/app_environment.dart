/// The build flavors of the app. Names must match the native flavor names
/// (Android `productFlavors`, iOS schemes) and the `env/.env.<name>` files.
enum AppEnvironment {
  development,
  staging,
  production;

  bool get isDevelopment => this == AppEnvironment.development;
  bool get isStaging => this == AppEnvironment.staging;
  bool get isProduction => this == AppEnvironment.production;

  /// Corner-banner label so testers always know which backend they're on.
  /// Null for production (no banner).
  String? get bannerLabel => switch (this) {
    AppEnvironment.development => 'DEV',
    AppEnvironment.staging => 'STAGING',
    AppEnvironment.production => null,
  };
}
