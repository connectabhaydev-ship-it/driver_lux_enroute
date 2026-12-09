import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../rides/domain/entities/ride.dart';

/// A ride on a History tab: route, pickup time, the ride's status (when
/// [showStatus]; design: Completed / Cancelled tabs only) and the ride's
/// total from the fare breakdown (else the estimate; hidden without either). Tapping it calls [onTap]
/// (the History screen opens Ride Details).
class HistoryRideCard extends StatelessWidget {
  const HistoryRideCard({
    required this.ride,
    this.showStatus = true,
    this.onTap,
    super.key,
  });

  final Ride ride;
  final bool showStatus;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = ride.tripStatus;
    final total = ride.fareTotal;
    return RideSummaryCard(
      pickup: ride.pickup ?? AppStrings.emptyValue,
      dropOff: ride.dropOff,
      at: ride.shownAt,
      status: switch (status) {
        final status? when showStatus => AppStatusLabel(
          key: HistoryWidgetKeys.statusLabel(ride.id),
          text: status.label(context.l10n),
          tone: status.tone,
        ),
        _ => null,
      },
      trailing: switch (total) {
        final total? => RideAmountText(
          CurrencyUtils.format(total, currencyCode: ride.currencyCode),
          key: HistoryWidgetKeys.amountText(ride.id),
        ),
        null => null,
      },
      onTap: onTap,
    );
  }
}
