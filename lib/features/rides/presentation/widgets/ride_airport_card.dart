import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';

/// An airport ride's details in their own card (same card as the fare
/// breakdown): the meet & greet customer name, terminal and flight number.
/// Empty when none apply ([hasAny]).
class RideAirportCard extends StatelessWidget {
  const RideAirportCard({required this.ride, super.key});

  final Ride ride;

  /// Whether the ride has any airport detail to show.
  static bool hasAny(Ride ride) =>
      ride.isAirportBooking &&
      [
        _name(ride),
        ride.airportTerminalDetails,
        ride.flightNumber,
      ].any((value) => value != null && value.isNotEmpty);

  /// The meet & greet sign name, only when the rider booked that service.
  static String? _name(Ride ride) =>
      ride.isMeetAndGreetService ? ride.meetAndGreetUserName : null;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = [
      (
        RidesWidgetKeys.detailsMeetAndGreetNameRow,
        l10n.kCustomerName,
        _name(ride),
      ),
      (
        RidesWidgetKeys.detailsTerminalRow,
        l10n.kTerminalNumber,
        ride.airportTerminalDetails,
      ),
      (
        RidesWidgetKeys.detailsFlightNumberRow,
        l10n.kFlightNumber,
        ride.flightNumber,
      ),
    ];
    final shown = [
      for (final (key, label, value) in rows)
        if (value != null && value.isNotEmpty)
          AppDetailRow(key: key, label: label, value: value),
    ];
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, row) in shown.indexed) ...[
            if (i > 0) AppSpacing.vGapSmd,
            row,
          ],
        ],
      ),
    );
  }
}
