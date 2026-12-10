/// Which part of a ride the live route shows: the driver's way to the
/// pickup, or the ride from pickup to drop-off.
enum RouteLeg {
  toPickup,
  toDropOff;

  /// The leg starts at the driver's live position.
  bool get startsAtDriver => this == toPickup;
}
