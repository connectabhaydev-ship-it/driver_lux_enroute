import 'package:material_ui/material_ui.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// One ride in Latest Transactions: route, pickup time, payout status and the
/// driver's amount (design: Earnings card; same shape as the customer trip
/// card).
class EarningsTransactionCard extends StatelessWidget {
  const EarningsTransactionCard({
    required this.pickup,
    required this.amount,
    this.status,
    this.dropOff,
    this.at,
    this.amountKey,
    super.key,
  });

  final String pickup;

  /// Null or empty for hourly rides (pickup only).
  final String? dropOff;

  /// Null shows a dash.
  final DateTime? at;

  /// The formatted amount, e.g. `$80`.
  final String amount;

  /// The ride's payout (`driverPaymentStatus`); null hides the label.
  final DriverPayoutStatus? status;
  final Key? amountKey;

  @override
  Widget build(BuildContext context) => RideSummaryCard(
    pickup: pickup,
    dropOff: dropOff,
    at: at,
    status: switch (status) {
      final status? => AppStatusLabel(
        text: status.label(context.l10n),
        tone: status.tone,
      ),
      null => null,
    },
    // Centred on the date + status lines.
    trailing: RideAmountText(amount, key: amountKey),
  );
}
