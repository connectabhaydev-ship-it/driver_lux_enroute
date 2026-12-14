import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';
import 'ride_rider_header.dart';
import 'ride_vehicle_row.dart';

/// One card with the rider (photo, name, rating and [riderActions]), the
/// vehicle in a white inner card, then the booking ID (design: Ride Details /
/// Ride Request). Each part shows only when the ride has it; hidden when none.
class RideOverviewCard extends StatelessWidget {
  const RideOverviewCard({
    required this.ride,
    required this.riderKey,
    required this.vehicleKey,
    required this.bookingIdKey,
    this.showRider = true,
    this.riderActions = const [],
    super.key,
  });

  final Ride ride;
  final Key riderKey;
  final Key vehicleKey;
  final Key bookingIdKey;

  /// Off when the rider's details are private for this ride.
  final bool showRider;
  final List<Widget> riderActions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final colors = context.colors;
    final rider = showRider ? ride.rider : null;
    final vehicle = ride.vehicle;
    final ticketId = ride.ticketId;
    final hasTicket = ticketId != null && ticketId.isNotEmpty;
    final parts = <Widget>[
      if (rider != null)
        RideRiderHeader(key: riderKey, rider: rider, actions: riderActions),
      if (vehicle != null)
        AppSectionCard(
          color: colors.surface,
          child: RideVehicleRow(
            key: vehicleKey,
            name: vehicle.name ?? AppStrings.emptyValue,
            imageUrl: vehicle.imageUrl,
            fare: ride.fareTotal,
            currencyCode: ride.currencyCode,
            minutes: ride.tripMinutes,
            miles: ride.tripMiles,
            fareBelowName: true,
          ),
        ),
      if (hasTicket)
        Text.rich(
          key: bookingIdKey,
          TextSpan(
            text: l10n.kBookingIdLabel,
            style: text.bodyMedium,
            children: [
              TextSpan(
                text: ticketId,
                style: text.titleSmall?.copyWith(fontWeight: AppFonts.semiBold),
              ),
            ],
          ),
        ),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final part in parts) ...[
            part,
            if (part != parts.last) AppSpacing.vGapMd,
          ],
        ],
      ),
    );
  }
}
