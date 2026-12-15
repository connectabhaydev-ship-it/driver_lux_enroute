import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/ride_route/ride_route_cubit.dart';

/// Provides Ride Details' [RideRouteCubit] (pickup → drop-off, fetched
/// once) to [child], so the map draws the line and the vehicle row reads
/// its time and distance from the same response. A finished ride
/// ([Ride.isOver]) never calls the route API: only its cached route is used.
class RideRouteScope extends StatelessWidget {
  const RideRouteScope({required this.ride, required this.child, super.key});

  final Ride ride;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final (pickup, dropOff) = (ride.pickupLocation, ride.dropOffLocation);
    // A new pickup or drop-off (push) makes a new cubit, which fetches the
    // route for the new ends.
    return BlocProvider(
      key: ValueKey((pickup, dropOff)),
      create: (_) {
        final route = getIt<RideRouteCubit>(param1: ride.id);
        if (ride.isOver) return route..restore(pickup, dropOff);
        return route..load(pickup, dropOff);
      },
      child: child,
    );
  }
}

/// Rounded route map at the top of Ride Details (same as the customer trip
/// map): pickup dot and drop-off dot with the driving route, or the
/// location pin when only one end is known, each with a label chip. A
/// finished ride shows its cached route, else a straight line between the
/// pins. Needs a [RideRouteScope] above it.
class RideRouteMap extends StatelessWidget {
  const RideRouteMap({required this.ride, super.key});

  final Ride ride;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: AppSizes.tripMapAspectRatio,
    child: ClipRRect(
      borderRadius: AppRadius.tripCard,
      child: BlocSelector<RideRouteCubit, RideRouteState, List<GeoPoint>>(
        selector: (route) => ride.isOver
            ? route.finishedRoute(ride.pickupLocation, ride.dropOffLocation)
            : route.fullRoute,
        builder: (context, route) =>
            AppMap(markers: rideMarkers(context, ride), route: route),
      ),
    ),
  );
}

/// The pickup dot and drop-off dot of [ride], each with its caption chip
/// (address below),
/// or the location pin when only one end is known. Shared by every ride map.
List<AppMapMarker> rideMarkers(BuildContext context, Ride ride) {
  final l10n = context.l10n;
  final (pickup, dropOff) = (ride.pickupLocation, ride.dropOffLocation);
  if (pickup == null || dropOff == null) {
    return [
      if (pickup ?? dropOff case final point?)
        AppMapMarker(
          point: point,
          type: AppMapMarkerType.location,
          label: pickup != null ? l10n.kPickupCaption : l10n.kDropOffCaption,
          detail: pickup != null ? ride.pickup : ride.dropOff,
        ),
    ];
  }
  return [
    AppMapMarker(
      point: pickup,
      type: AppMapMarkerType.pickup,
      label: l10n.kPickupCaption,
      detail: ride.pickup,
    ),
    AppMapMarker(
      point: dropOff,
      type: AppMapMarkerType.dropOff,
      label: l10n.kDropOffCaption,
      detail: ride.dropOff,
    ),
  ];
}
