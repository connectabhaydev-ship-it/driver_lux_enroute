import '../localization/l10n/app_localizations.dart';

/// A help option on Ride Support. UI text: [RideSupportTopicX].
enum RideSupportTopic { pickupOrDriver, farePaymentCancellation }

/// UI text for [RideSupportTopic].
extension RideSupportTopicX on RideSupportTopic {
  /// "Pickup or driver issue", "Fare, payment or cancellation".
  String title(AppLocalizations l10n) => switch (this) {
    RideSupportTopic.pickupOrDriver => l10n.kSupportPickupOrDriver,
    RideSupportTopic.farePaymentCancellation => l10n.kSupportFarePayment,
  };

  /// The one-line hint under the title.
  String description(AppLocalizations l10n) => switch (this) {
    RideSupportTopic.pickupOrDriver => l10n.kSupportPickupOrDriverHint,
    RideSupportTopic.farePaymentCancellation => l10n.kSupportFarePaymentHint,
  };
}
