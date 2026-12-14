import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../rides/domain/entities/ride.dart';
import '../../../rides/presentation/widgets/ride_status_label.dart';

/// A ride on History's Completed / Cancelled tab: route, pickup time, the
/// ride's status and its total from the fare breakdown (else the estimate; hidden without either). Tapping it calls [onTap]
/// (the History screen opens Ride Details).
class HistoryRideCard extends StatelessWidget {
  const HistoryRideCard({required this.ride, this.onTap, super.key});

  final Ride ride;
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
        final status? => RideStatusLabel(
          status: status,
          labelKey: HistoryWidgetKeys.statusLabel(ride.id),
        ),
        null => null,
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
