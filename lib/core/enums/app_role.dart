/// Which Lux Enroute app this build is. The only value that differs between
/// the customer and driver apps' shared code ([AppConstants.appRole]).
enum AppRole {
  customer,
  driver;

  bool get isDriver => this == AppRole.driver;
}
