import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';
import 'decline_ride_link.dart';
import 'ride_offer_countdown.dart';

/// A ride request (open dispatch offer) in Upcoming Rides: route, pickup
/// time, a "New request" badge, the time left to answer, Accept and a red
/// Reject link. Tapping the card opens Ride Details (offer mode). [sending] is the answer in flight for this ride, if any.
class RideRequestCard extends StatelessWidget {
  const RideRequestCard({
    required this.ride,
    required this.onAccept,
    required this.onReject,
    this.onExpired,
    this.onTap,
    this.sending,
    super.key,
  });

  final Ride ride;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  /// The offer ran out (not called while an answer is being sent).
  final VoidCallback? onExpired;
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
      footer: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (ride.dispatch.offer case final offer?) ...[
            RideOfferCountdown(
              offer: offer,
              textKey: RidesWidgetKeys.requestCardCountdownText(ride.id),
              onExpired: sending == null ? onExpired : null,
            ),
            AppSpacing.vGapMd,
          ],
          AppButton.success(
            key: RidesWidgetKeys.acceptButton(ride.id),
            label: l10n.kAccept,
            isLoading: sending == DriverStatus.accept,
            onPressed: sending == null ? onAccept : null,
          ),
          DeclineRideLink(
            linkKey: RidesWidgetKeys.rejectButton(ride.id),
            label: l10n.kReject,
            loading: sending == DriverStatus.reject,
            onTap: sending == null ? onReject : null,
          ),
        ],
      ),
    );
  }
}
