import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/ride.dart';
import 'ride_status_label.dart';

/// An upcoming ride: route, pickup time, the ride's status (plus the
/// "Overdue" chip) and a "View ride details ›" link
/// (same link as the customer's trip card). The link opens Ride Details
/// ([onViewDetails]); the card runs [onTap] (Active Ride for an accepted
/// ride), else the link's action.
class UpcomingRideCard extends StatelessWidget {
  const UpcomingRideCard({
    required this.ride,
    this.onViewDetails,
    this.onTap,
    super.key,
  });

  final Ride ride;
  final VoidCallback? onViewDetails;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return RideSummaryCard(
      pickup: ride.pickup ?? AppStrings.emptyValue,
      dropOff: ride.dropOff,
      at: ride.scheduledAt,
      status: switch (ride.tripStatus) {
        final status? => RideStatusLabel(
          status: status,
          overdue: ride.showsOverdue,
          labelKey: RidesWidgetKeys.statusLabel(ride.id),
          overdueKey: RidesWidgetKeys.overdueBadge(ride.id),
        ),
        null => null,
      },
      onTap: onTap ?? onViewDetails,
      // The link takes its own width and sits on the card's end edge.
      trailing: Flexible(
        child: Align(
          alignment: AlignmentDirectional.centerEnd,
          child: AppTextLink(
            key: RidesWidgetKeys.viewDetailsLink(ride.id),
            text: context.l10n.kViewTripDetails,
            onTap: onViewDetails,
            style: context.text.labelMedium,
            // Design: 16 icon frame with a small chevron inside.
            trailing: SizedBox.square(
              dimension: AppSizes.iconXs,
              child: Center(
                child: UniversalImage(
                  path: Assets.svgs.arrowRight.path,
                  height: AppSizes.chevronGlyph,
                  color: colors.tertiary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
