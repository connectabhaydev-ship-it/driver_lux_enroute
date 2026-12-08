import '../design_system/design_system.dart';
import '../localization/l10n/app_localizations.dart';
import '../utils/enum_utils.dart';

/// Whether the admin has paid a driver's week (`status` on the Driver
/// Payments endpoints: `pending` / `paid`). UI text: [DriverPayoutStatusX].
enum DriverPayoutStatus {
  pending,
  paid;

  /// The API value, or null when unknown.
  static DriverPayoutStatus? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (s) => s.name);

  bool get isPaid => this == DriverPayoutStatus.paid;
}

/// UI text and tone for [DriverPayoutStatus].
extension DriverPayoutStatusX on DriverPayoutStatus {
  /// "Pending", "Paid".
  String label(AppLocalizations l10n) => switch (this) {
    DriverPayoutStatus.pending => l10n.kPending,
    DriverPayoutStatus.paid => l10n.kPaid,
  };

  /// Yellow pending, green paid.
  AppTone get tone => switch (this) {
    DriverPayoutStatus.pending => AppTone.warning,
    DriverPayoutStatus.paid => AppTone.success,
  };
}
