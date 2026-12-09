import '../utils/enum_utils.dart';

/// What a line of a booking's itemised fare is for (`fareBreakdown.charges[].key`).
/// The API doc lists no values: these are the ones the API sends; an unknown
/// key is null (the line still shows with its server `label`).
enum FareChargeKey {
  baseFare,
  distance,
  airportBooking,
  meetAndGreetService,
  minimumFareAdjustment;

  /// The API value, or null when empty, missing or unknown.
  static FareChargeKey? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);
}
