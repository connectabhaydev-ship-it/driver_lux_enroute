import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/services/maps_service/maps_service.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_vehicle.dart';
import '../bloc/ride_route/ride_route_cubit.dart';
import 'ride_rider_header.dart';
import 'ride_vehicle_row.dart';

/// One card with the rider (photo, name, rating and [riderActions]), the
/// vehicle in a white inner card, then the booking ID with the booked-on date
/// below it (design: Ride Details / Ride Request; same as the customer app's
/// Trip Details). Each part shows only when the ride has it; hidden when none.
class RideOverviewCard extends StatelessWidget {
  const RideOverviewCard({
    required this.ride,
    required this.riderKey,
    required this.vehicleKey,
    required this.bookingIdKey,
    this.bookedOnKey,
    this.showRider = true,
    this.riderActions = const [],
    this.estimateFromRoute = false,
    super.key,
  });

  final Ride ride;
  final Key riderKey;
  final Key vehicleKey;
  final Key bookingIdKey;
  final Key? bookedOnKey;

  /// Off when the rider's details are private for this ride.
  final bool showRider;
  final List<Widget> riderActions;

  /// Fills a time or distance the API lacks from the pickup → drop-off
  /// route of the [RideRouteCubit] above (Ride Details' [RideRouteScope]);
  /// off: the API's values only, hidden when missing.
  final bool estimateFromRoute;

  Widget _vehicleRow(RideVehicle vehicle, ({int minutes, num miles}) trip) =>
      RideVehicleRow(
        key: vehicleKey,
        name: vehicle.name ?? AppStrings.emptyValue,
        imageUrl: vehicle.imageUrl,
        fare: ride.driverEarning,
        currencyCode: ride.currencyCode,
        minutes: trip.minutes,
        miles: trip.miles,
        fareBelowName: true,
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final rider = showRider ? ride.rider : null;
    final vehicle = ride.vehicle;
    final ticketId = ride.ticketId;
    final hasTicket = ticketId != null && ticketId.isNotEmpty;
    final bookedAt = ride.createdAt;
    final parts = <Widget>[
      if (rider != null)
        RideRiderHeader(key: riderKey, rider: rider, actions: riderActions),
      if (vehicle != null)
        AppSectionCard(
          color: colors.surface,
          child: estimateFromRoute && ride.needsRouteEstimate
              ? BlocSelector<RideRouteCubit, RideRouteState, DrivingRoute>(
                  selector: (state) => state.rideEstimate,
                  builder: (context, route) => _vehicleRow(
                    vehicle,
                    ride.tripEstimate(
                      routeMinutes: route.minutes,
                      routeMiles: route.miles,
                    ),
                  ),
                )
              : _vehicleRow(vehicle, ride.tripEstimate()),
        ),
      if (hasTicket || bookedAt != null)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasTicket)
              _LabelValue(
                key: bookingIdKey,
                label: l10n.kBookingIdLabel,
                value: ticketId,
              ),
            if (hasTicket && bookedAt != null) AppSpacing.vGapXs,
            if (bookedAt != null)
              _LabelValue(
                key: bookedOnKey,
                label: l10n.kBookedOnLabel,
                value: context.pickupDateTime(bookedAt),
              ),
          ],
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

/// "Label: **value**" line (booking ID, booked on).
class _LabelValue extends StatelessWidget {
  const _LabelValue({required this.label, required this.value, super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Text.rich(
      TextSpan(
        text: label,
        style: text.bodyMedium,
        children: [
          TextSpan(
            text: value,
            style: text.titleSmall?.copyWith(fontWeight: AppFonts.semiBold),
          ),
        ],
      ),
    );
  }
}
