import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';

/// The booked hours, shown inside [RideTripCard] like the route stops: a
/// small accent caption over the value. Empty when none apply ([hasAny]).
/// Airport details (customer name, terminal, flight) sit with the note.
class RideExtraDetails extends StatelessWidget {
  const RideExtraDetails({required this.ride, super.key});

  final Ride ride;

  /// Whether the ride has any booking choice to show.
  static bool hasAny(Ride ride) {
    final hours = ride.fare.bookedHours;
    return hours != null && hours > 0;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hours = ride.fare.bookedHours;
    final items = [
      if (hours != null && hours > 0)
        _DetailItem(
          key: RidesWidgetKeys.detailsHoursRow,
          caption: l10n.kBookedHours,
          value: l10n.kHoursOption(hours.toInt()),
        ),
    ];
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items) ...[
          item,
          if (item != items.last) ...[
            AppSpacing.vGapSm,
            const CommonDivider(),
            AppSpacing.vGapSm,
          ],
        ],
      ],
    );
  }
}

/// A caption over its value, styled like a route stop.
class _DetailItem extends StatelessWidget {
  const _DetailItem({required this.caption, required this.value, super.key});

  final String caption;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(caption, style: text.bodySmall?.copyWith(color: colors.tertiary)),
        AppSpacing.vGapXxs,
        Text(value, style: text.bodyMedium?.copyWith(color: colors.onSurface)),
      ],
    );
  }
}
