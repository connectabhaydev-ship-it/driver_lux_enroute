import '../localization/l10n/app_localizations.dart';
import 'driver_payout_status.dart';

/// The All / Pending / Paid switch of Earnings. UI text: [EarningsFilterX].
enum EarningsFilter {
  all,
  pending,
  paid;

  /// The `status` query sent to Driver Payments (null = every week).
  DriverPayoutStatus? get status => switch (this) {
    EarningsFilter.all => null,
    EarningsFilter.pending => DriverPayoutStatus.pending,
    EarningsFilter.paid => DriverPayoutStatus.paid,
  };
}

/// UI text for [EarningsFilter].
extension EarningsFilterX on EarningsFilter {
  /// "All", "Pending", "Paid".
  String label(AppLocalizations l10n) => switch (this) {
    EarningsFilter.all => l10n.kAll,
    EarningsFilter.pending => l10n.kPending,
    EarningsFilter.paid => l10n.kPaid,
  };
}
