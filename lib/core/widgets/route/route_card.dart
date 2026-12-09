import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../common_divider.dart';
import 'route_stops.dart';

/// Bordered card with the PICKUP / DROP-OFF stops (pickup only when
/// [dropOff] is null or empty, e.g. hourly). White inside another card
/// ([onCard]), light gray on its own (trip details, Choose Ride).
/// [footer] sits under the stops after a divider (Ride Request: note and
/// booking choices).
class RouteCard extends StatelessWidget {
  const RouteCard({
    required this.pickup,
    this.dropOff,
    this.onCard = false,
    this.addressMaxLines,
    this.footer,
    super.key,
  });

  final String pickup;
  final String? dropOff;
  final bool onCard;

  /// See [RouteStops.addressMaxLines].
  final int? addressMaxLines;

  /// Extra content below the stops, after a divider.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final dropOff = this.dropOff;
    final footer = this.footer;
    final stops = RouteStops(
      accentCaptions: true,
      divided: true,
      addressMaxLines: addressMaxLines,
      stops: [
        RouteStop(caption: l10n.kPickupCaption, address: pickup),
        if (dropOff != null && dropOff.isNotEmpty)
          RouteStop(caption: l10n.kDropOffCaption, address: dropOff),
      ],
    );
    return Container(
      padding: AppSpacing.card,
      decoration: BoxDecoration(
        color: onCard ? colors.surface : colors.surfaceContainerHighest,
        borderRadius: onCard ? AppRadius.card : AppRadius.tripCard,
        border: Border.all(
          color: colors.outlineVariant,
          width: AppSizes.borderThin,
        ),
      ),
      child: footer == null
          ? stops
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                stops,
                AppSpacing.vGapSmd,
                const CommonDivider(),
                AppSpacing.vGapSmd,
                footer,
              ],
            ),
    );
  }
}
