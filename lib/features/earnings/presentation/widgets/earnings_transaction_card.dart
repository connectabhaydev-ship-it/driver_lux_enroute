import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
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
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    return AppSectionCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RouteCard(
            pickup: pickup,
            dropOff: dropOff,
            onCard: true,
            addressMaxLines: AppConstants.addressPreviewMaxLines,
          ),
          AppSpacing.vGapSmd,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      switch (at) {
                        final at? => context.pickupDateTime(at),
                        null => AppStrings.emptyValue,
                      },
                      style: text.labelMedium?.copyWith(color: colors.outline),
                    ),
                    if (status case final status?) ...[
                      AppSpacing.vGapXxs,
                      AppStatusLabel(
                        text: status.label(context.l10n),
                        tone: status.tone,
                      ),
                    ],
                  ],
                ),
              ),
              AppSpacing.hGapSm,
              // Large Text (18), bold; centred on the date + status lines.
              Text(
                amount,
                key: amountKey,
                style: text.titleMedium?.copyWith(fontWeight: AppFonts.bold),
                maxLines: 1,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
