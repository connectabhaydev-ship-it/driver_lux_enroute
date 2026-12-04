import '../utils/enum_utils.dart';

/// A line of a fare breakdown (`amountBreakdown[].type`). Discounts are
/// sent as negative amounts.
enum FareComponentType {
  baseFare,
  pickDropDistance,
  pickDropMinimum,
  hourlyTime,
  airportBooking,
  meetAndGreetService,
  waitingCharges,
  couponDiscount,
  referralDiscount,
  cancellationCharges;

  /// The API value, or null when unknown.
  static FareComponentType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.name);

  bool get isDiscount =>
      this == FareComponentType.couponDiscount ||
      this == FareComponentType.referralDiscount;
}
