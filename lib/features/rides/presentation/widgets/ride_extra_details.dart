import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';

/// The booking choices as read-only lines, only those that apply: booking
/// code, hours, airport terminal / flight, meet & greet (and its sign name),
/// booster seat (same as the customer's trip details). Hidden when none
/// apply. [showBoosterSeat] is off where the screen shows the seat itself
/// (Ride Request).
class RideExtraDetails extends StatelessWidget {
  const RideExtraDetails({
    required this.ride,
    this.showBoosterSeat = true,
    super.key,
  });

  final Ride ride;
  final bool showBoosterSeat;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = ride.fare.bookedHours;
    final ticketId = ride.ticketId;
    final signName = ride.meetAndGreetUserName;
    final rows = [
      if (ticketId != null && ticketId.isNotEmpty)
        AppDetailRow(
          key: RidesWidgetKeys.detailsBookingIdRow,
          label: l10n.kBookingId,
          value: ticketId,
        ),
      if (hours != null && hours > 0)
        AppDetailRow(
          key: RidesWidgetKeys.detailsHoursRow,
          label: l10n.kBookedHours,
          value: l10n.kHoursOption(hours.toInt()),
        ),
      if (ride.isAirportBooking) ...[
        AppDetailRow(
          key: RidesWidgetKeys.detailsTerminalRow,
          label: l10n.kTerminalNumber,
          value: ride.airportTerminalDetails ?? '',
        ),
        AppDetailRow(
          key: RidesWidgetKeys.detailsFlightNumberRow,
          label: l10n.kFlightNumber,
          value: ride.flightNumber ?? '',
        ),
        if (ride.isMeetAndGreetService) ...[
          AppDetailRow(
            key: RidesWidgetKeys.detailsMeetAndGreetRow,
            label: l10n.kMeetAndGreetService,
            value: l10n.kIncluded,
          ),
          if (signName != null && signName.isNotEmpty)
            AppDetailRow(
              key: RidesWidgetKeys.detailsMeetAndGreetNameRow,
              label: l10n.kCustomerName,
              value: signName,
            ),
        ],
      ],
      if (showBoosterSeat && ride.hasBoosterSeat)
        AppDetailRow(
          key: RidesWidgetKeys.detailsBoosterSeatRow,
          label: l10n.kKidsBoosterSeat,
          value: l10n.kIncluded,
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: AppSpacing.md),
      child: AppSectionCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in rows) ...[
              row,
              if (row != rows.last) AppSpacing.vGapSmd,
            ],
          ],
        ),
      ),
    );
  }
}
