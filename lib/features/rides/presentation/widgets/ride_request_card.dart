import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';
import 'ride_answer_buttons.dart';

/// A ride request (open dispatch offer) in Upcoming Rides: route, pickup
/// time, a "New request" badge and Reject / Accept. Tapping the card opens
/// Ride Request. [sending] is the answer in flight for this ride, if any.
class RideRequestCard extends StatelessWidget {
  const RideRequestCard({
    required this.ride,
    required this.onAccept,
    required this.onReject,
    this.onTap,
    this.sending,
    super.key,
  });

  final Ride ride;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback? onTap;
  final DriverStatus? sending;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RideSummaryCard(
      pickup: ride.pickup ?? AppStrings.emptyValue,
      dropOff: ride.dropOff,
      at: ride.scheduledAt,
      onTap: onTap,
      trailing: AppToneBadge(
        key: RidesWidgetKeys.requestBadge(ride.id),
        label: l10n.kNewRideRequest,
        tone: AppTone.warning,
      ),
      footer: RideAnswerButtons(
        acceptKey: RidesWidgetKeys.acceptButton(ride.id),
        rejectKey: RidesWidgetKeys.rejectButton(ride.id),
        sending: sending,
        onAccept: onAccept,
        onReject: onReject,
      ),
    );
  }
}
