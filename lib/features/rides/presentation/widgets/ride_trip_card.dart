import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';
import 'ride_extra_details.dart';

/// The trip card (design: Ride Details / Ride Request): pickup date and time
/// with [details] under it, the PICKUP / DROP-OFF stops, then after a divider
/// the booked hours ([RideExtraDetails], styled like the stops), the booster
/// seat and meet & greet as read-only ticks, then the meet & greet customer
/// name, airport terminal, flight number and the rider's note (label + text).
class RideTripCard extends StatelessWidget {
  const RideTripCard({
    required this.ride,
    required this.dateTimeKey,
    required this.noteKey,
    required this.boosterSeatKey,
    this.details = const [],
    this.showAirportDetails = true,
    super.key,
  });

  final Ride ride;
  final Key dateTimeKey;
  final Key noteKey;
  final Key boosterSeatKey;

  /// Lines under the date (status, earning, cancellation …).
  final List<Widget> details;

  /// Whether the customer name, terminal and flight show in this card; off
  /// where the screen shows them in their own card (Ride Details).
  final bool showAirportDetails;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final hasExtras = RideExtraDetails.hasAny(ride);
    final airport = ride.isAirportBooking;
    final airportRows = airport && showAirportDetails;
    final signName = ride.meetAndGreetUserName;
    final rest = [
      if (ride.hasBoosterSeat)
        AppCheckbox(
          key: boosterSeatKey,
          value: true,
          // Read-only: the rider chose it.
          onChanged: (_) {},
          label: l10n.kIncludingKidsBoosterSeat,
        ),
      if (airport && ride.isMeetAndGreetService)
        AppCheckbox(
          key: RidesWidgetKeys.detailsMeetAndGreetRow,
          value: true,
          // Read-only: the rider chose it.
          onChanged: (_) {},
          label: l10n.kMeetAndGreetService,
        ),
      if (airportRows && ride.isMeetAndGreetService)
        ?_LabeledText.orNull(
          key: RidesWidgetKeys.detailsMeetAndGreetNameRow,
          label: l10n.kCustomerName,
          value: signName,
        ),
      if (airportRows)
        ?_LabeledText.orNull(
          key: RidesWidgetKeys.detailsTerminalRow,
          label: l10n.kTerminalNumber,
          value: ride.airportTerminalDetails,
        ),
      if (airportRows)
        ?_LabeledText.orNull(
          key: RidesWidgetKeys.detailsFlightNumberRow,
          label: l10n.kFlightNumber,
          value: ride.flightNumber,
        ),
      ?_LabeledText.orNull(
        key: noteKey,
        label: l10n.kNoteLabel,
        value: ride.note,
      ),
    ];
    return RouteCard(
      pickup: ride.pickup ?? AppStrings.emptyValue,
      dropOff: ride.dropOff,
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            switch (ride.shownAt) {
              final at? => context.pickupDateTime(at),
              null => AppStrings.emptyValue,
            },
            key: dateTimeKey,
            style: text.titleMedium,
          ),
          ...details,
        ],
      ),
      footer: hasExtras || rest.isNotEmpty
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasExtras) RideExtraDetails(ride: ride),
                if (hasExtras && rest.isNotEmpty) ...[
                  AppSpacing.vGapSm,
                  const CommonDivider(),
                  AppSpacing.vGapSmd,
                ],
                for (final (i, item) in rest.indexed) ...[
                  if (i > 0) AppSpacing.vGapSm,
                  item,
                ],
              ],
            )
          : null,
    );
  }
}

/// A bold label over its value in muted small text (the rider's note style).
class _LabeledText extends StatelessWidget {
  const _LabeledText({required this.label, required this.value, super.key});

  /// Null when [value] is empty, so the row is left out.
  static _LabeledText? orNull({
    required Key key,
    required String label,
    required String? value,
  }) => value == null || value.isEmpty
      ? null
      : _LabeledText(key: key, label: label, value: value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: text.labelLarge),
        AppSpacing.vGapXs,
        Text(
          value,
          style: text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
