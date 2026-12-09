import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../rides/domain/entities/ride.dart';

/// A ride on a History tab: route, pickup time, the ride's status (when
/// [showStatus]; design: Completed / Cancelled tabs only) and the driver's
/// amount (hidden until the server sets one).
class HistoryRideCard extends StatelessWidget {
  const HistoryRideCard({
    required this.ride,
    this.showStatus = true,
    super.key,
  });

  final Ride ride;
  final bool showStatus;

  @override
  Widget build(BuildContext context) {
    final status = ride.status?.tripStatus;
    final amount = ride.driverAmount;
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
      trailing: switch (amount) {
        final amount? => RideAmountText(
          CurrencyUtils.format(amount),
          key: HistoryWidgetKeys.amountText(ride.id),
        ),
        null => null,
      },
      // TODO(history): open the ride's details on tap (not in the design;
      // Ride Details is nested under the Upcoming Rides tab).
    );
  }
}
