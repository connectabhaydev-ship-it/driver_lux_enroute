import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/localization/app_l10n.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/utils/url_launcher_utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../args/ride_args.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../bloc/ride_progress/ride_progress_cubit.dart';
import '../bloc/ride_route/ride_route_cubit.dart';
import '../bloc/ride_tracking/ride_tracking_cubit.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/cancel_ride_link.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_contact_actions.dart';
import '../widgets/ride_rider_header.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_start_gate.dart';
import '../widgets/ride_watch.dart';
import 'rate_rider_screen.dart';

/// Active Ride: full-bleed map (route, pins and the driver's position) with
/// the ride in a sheet: title, rider (call), booking ID, booked on, pickup
/// time, route and one button for the next step — Enroute → Arrived →
/// Start Ride → Complete Ride (after a confirm). "Cancel" gives the ride up
/// until the trip starts. Each step updates the list through [onProgress];
/// a completed trip is replaced by Rate Rider.
class ActiveRideScreen extends StatelessWidget {
  const ActiveRideScreen({
    required this.ride,
    this.onProgress,
    this.onAnswer,
    super.key,
  });

  final Ride ride;
  final ValueChanged<Ride>? onProgress;
  final ValueChanged<RideAssignmentState>? onAnswer;

  static const String path = 'active';
  static const String routeName = '${RoutePaths.history}/$path';

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<RideProgressCubit>(param1: ride)),
      BlocProvider(
        create: (_) =>
            getIt<RideTrackingCubit>(param1: ride.id)
              ..track(recording: ride.status == BookingStatus.onTrip),
      ),
      BlocProvider(create: (_) => getIt<RideAssignmentCubit>()),
    ],
    // A push may change the ride (hours, destination: synced into the
    // progress cubit), or take it away (closes the screen).
    child: Builder(
      builder: (context) => RideWatch(
        ride: ride,
        onChanged: context.read<RideProgressCubit>().sync,
        builder: (_, _) => _ActiveRideListeners(
          onProgress: onProgress,
          onAnswer: onAnswer,
          child: const _ActiveRideView(),
        ),
      ),
    ),
  );
}

/// Toasts each step and the cancel, keeps the list in step, records the
/// trail once the trip starts and opens Rate Rider when it completes.
class _ActiveRideListeners extends StatelessWidget {
  const _ActiveRideListeners({
    required this.child,
    this.onProgress,
    this.onAnswer,
  });

  final Widget child;
  final ValueChanged<Ride>? onProgress;
  final ValueChanged<RideAssignmentState>? onAnswer;

  void _onStep(BuildContext context, RideProgressState state) {
    if (state.apiStatus.isError) {
      if (state.errorMessage case final message?) {
        alertService.showErrorMessage(message);
      }
      return;
    }
    if (!state.apiStatus.isSuccess) return;
    final l10n = context.l10n;
    final message = state.successMessage ?? '';
    alertService.showSuccessMessage(
      message.isEmpty
          ? (state.step ?? BookingStatus.enRoute).stepDoneMessage(l10n)
          : message,
    );
    final ride = state.ride;
    onProgress?.call(ride);
    final tracking = context.read<RideTrackingCubit>();
    if (ride.status == BookingStatus.completed) {
      unawaited(tracking.finish());
      context.pushReplacement(
        RateRiderScreen.routeName,
        extra: RideArgs(ride: ride),
      );
    } else {
      tracking.track(recording: ride.status == BookingStatus.onTrip);
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<RideProgressCubit, RideProgressState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStep,
        child: RideAssignmentListener(
          onSuccess: (answer) {
            unawaited(context.read<RideTrackingCubit>().finish());
            onAnswer?.call(answer);
            Navigator.maybePop(context);
          },
          child: child,
        ),
      );
}

class _ActiveRideView extends StatefulWidget {
  const _ActiveRideView();

  @override
  State<_ActiveRideView> createState() => _ActiveRideViewState();
}

class _ActiveRideViewState extends State<_ActiveRideView> {
  /// Sheet height (fraction of its space); the buttons ride on top.
  final _sheetExtent = ValueNotifier<double>(AppSizes.draggableSheetInitial);

  /// The map, so the re-center button above the sheet can move its camera.
  final _mapKey = GlobalKey<AppMapState>();

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _follow);
  }

  /// Back in the app: follows the position again if location was turned on
  /// meanwhile, so a ride on trip doesn't lose its trail.
  void _follow() {
    final ride = context.read<RideProgressCubit>().state;
    if (ride.nextStep == null) return;
    context.read<RideTrackingCubit>().track(
      recording: ride.ride.status == BookingStatus.onTrip,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _sheetExtent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Map behind the status bar: dark icons, set here so a
      // previous screen's light style doesn't stick.
      value: AppSystemUi.dark,
      child: Scaffold(
        key: RidesWidgetKeys.activePage,
        body: Stack(
          children: [
            Positioned.fill(child: _ActiveRideMap(mapKey: _mapKey)),
            SafeArea(
              bottom: false,
              child: LayoutBuilder(
                builder: (context, constraints) => Stack(
                  children: [
                    // Back (left) and re-center (right) over the map, just
                    // above the sheet; they slide away when it opens fully.
                    ValueListenableBuilder<double>(
                      valueListenable: _sheetExtent,
                      builder: (context, extent, child) => Positioned(
                        left: AppSpacing.screenHorizontal,
                        right: AppSpacing.screenHorizontal,
                        bottom: constraints.maxHeight * extent + AppSpacing.lg,
                        child: child!,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          AppCircleButton.back(onTap: () => context.pop()),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const _OpenInMapsButton(),
                              MapFocusButton.recenter(
                                onTap: () =>
                                    unawaited(_mapKey.currentState?.recenter()),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AppDraggableSheet(
                      onExtentChanged: (extent) => _sheetExtent.value = extent,
                      child: const _RideSheet(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The route with its pins and the driver's car, kept clear of the resting
/// sheet. Shows only the route still ahead of the car: before the pickup
/// its way there plus the ride to the drop-off, then what is left of the
/// ride ([RideRouteState.ahead]). Each leg is fetched once (cached per
/// ride); each accepted fix of the driver's own location cuts off the
/// travelled part ([RideRouteCubit.progress]).
class _ActiveRideMap extends StatelessWidget {
  const _ActiveRideMap({required this.mapKey});

  final GlobalKey<AppMapState> mapKey;

  @override
  Widget build(BuildContext context) {
    final ride = context.read<RideProgressCubit>().state.ride;
    final position = context.read<RideTrackingCubit>().state.position;
    return BlocProvider(
      create: (_) {
        final route = getIt<RideRouteCubit>(param1: ride.id);
        unawaited(route.track(ride));
        if (position != null) unawaited(route.progress(position));
        return route;
      },
      child: MultiBlocListener(
        listeners: [
          // A step or a push changes the leg or moves an end.
          BlocListener<RideProgressCubit, RideProgressState>(
            listenWhen: (a, b) =>
                a.ride.tripStatus != b.ride.tripStatus ||
                a.ride.type != b.ride.type ||
                a.ride.pickupLocation != b.ride.pickupLocation ||
                a.ride.dropOffLocation != b.ride.dropOffLocation,
            listener: (context, state) =>
                unawaited(context.read<RideRouteCubit>().track(state.ride)),
          ),
          // Once per accepted fix, never per animation frame.
          BlocListener<RideTrackingCubit, RideTrackingState>(
            listenWhen: (a, b) => a.fix != b.fix && b.position != null,
            listener: (context, state) => unawaited(
              context.read<RideRouteCubit>().progress(state.position!),
            ),
          ),
        ],
        child: _mapLayout(),
      ),
    );
  }

  /// The map: the line is joined once per route change; the car moves
  /// with each accepted fix (the camera stays put).
  Widget _mapLayout() => LayoutBuilder(
    builder: (context, constraints) {
      final top = MediaQuery.paddingOf(context).top;
      final padding = EdgeInsets.only(
        top: top,
        bottom: (constraints.maxHeight - top) * AppSizes.draggableSheetInitial,
      );
      return BlocSelector<
        RideRouteCubit,
        RideRouteState,
        (List<GeoPoint>, List<GeoPoint>)
      >(
        selector: (state) => state.ahead,
        builder: (context, ahead) {
          final route = RideRouteState.joined(ahead);
          return BlocSelector<
            RideTrackingCubit,
            RideTrackingState,
            LocationFix?
          >(
            selector: (state) => state.fix,
            builder: (context, fix) => KeyedSubtree(
              key: RidesWidgetKeys.activeMap,
              child: AppMap(
                key: mapKey,
                // Its own refit button sits above the sheet.
                showRecenter: false,
                initialTarget:
                    fix?.point ??
                    context.read<RideProgressCubit>().state.ride.pickupLocation,
                markers: [
                  ...rideMarkers(
                    context,
                    context.read<RideProgressCubit>().state.ride,
                  ),
                  if (fix != null)
                    AppMapMarker(
                      point: fix.point,
                      type: AppMapMarkerType.driver,
                      // Null keeps the last heading shown.
                      rotation: fix.heading,
                      motion: fix.isStopped
                          ? AppMapMarkerMotion.settle
                          : AppMapMarkerMotion.follow,
                    ),
                ],
                route: route,
                padding: padding,
              ),
            ),
          );
        },
      );
    },
  );
}

/// The ride in the sheet: title, rider, booking details, route, the next
/// step and Cancel.
class _RideSheet extends StatelessWidget {
  const _RideSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    return BlocSelector<RideProgressCubit, RideProgressState, Ride>(
      selector: (state) => state.ride,
      builder: (context, ride) => Padding(
        padding: AppSpacing.screen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              (ride.type ?? BookingType.pointToPoint).requestTitle(l10n),
              key: RidesWidgetKeys.activeTitleText,
              style: text.headlineLarge,
            ),
            if (ride.rider case final rider?) ...[
              AppSpacing.vGapMd,
              RideRiderHeader(
                key: RidesWidgetKeys.activeRiderHeader,
                rider: rider,
                actions: rideContactActions(
                  context,
                  rider,
                  chatKey: RidesWidgetKeys.activeChatButton,
                  chatBadgeKey: RidesWidgetKeys.activeChatUnreadBadge,
                  callKey: RidesWidgetKeys.activeCallButton,
                ),
              ),
            ],
            AppSpacing.vGapMd,
            _BookingDetails(ride: ride),
            AppSpacing.vGapMd,
            RouteCard(
              key: RidesWidgetKeys.activeRouteBox,
              pickup: ride.pickup ?? AppStrings.emptyValue,
              dropOff: ride.dropOff,
            ),
            AppSpacing.vGapMd,
            const _StepButton(),
            // No gap: the link's line height already spaces it.
            if (ride.tripStatus?.canCancel ?? false) const _CancelLink(),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}

/// Where the driver navigates: the pickup until the rider is on board, then
/// the drop-off (none on an hourly ride).
GeoPoint? _mapsTarget(Ride ride) => (ride.tripStatus?.headsToDropOff ?? false)
    ? ride.dropOffLocation
    : ride.pickupLocation;

/// An hourly ride under way opens the plain map; otherwise a target is needed.
bool _canOpenMaps(Ride ride) =>
    _mapsTarget(ride) != null ||
    ((ride.type?.isHourly ?? false) &&
        (ride.tripStatus?.headsToDropOff ?? false));

/// Opens directions to [target], or the plain map when there is none.
Future<void> _openInMaps(GeoPoint? target) async {
  final opened = target == null
      ? await UrlLauncherUtils.openMaps()
      : await UrlLauncherUtils.openDirections(
          target.latitude,
          target.longitude,
        );
  if (!opened) alertService.showErrorMessage(appL10n.kCouldNotOpenLink);
}

/// Directions over the map, above re-center; hidden when there is nowhere
/// to go.
class _OpenInMapsButton extends StatelessWidget {
  const _OpenInMapsButton();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<RideProgressCubit, RideProgressState, Ride>(
        selector: (state) => state.ride,
        builder: (context, ride) {
          if (!_canOpenMaps(ride)) return const SizedBox.shrink();
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppCircleButton(
                key: RidesWidgetKeys.activeOpenInMapsButton,
                icon: UniversalImage(path: Assets.svgs.directions.path),
                semanticLabel: context.l10n.kOpenInGoogleMaps,
                onTap: () => unawaited(_openInMaps(_mapsTarget(ride))),
              ),
              AppSpacing.vGapMd,
            ],
          );
        },
      );
}

/// Booking ID and booked-on side by side, then the pickup time.
class _BookingDetails extends StatelessWidget {
  const _BookingDetails({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final ticketId = ride.ticketId;
    final bookedAt = ride.createdAt;
    final pickupAt = ride.shownAt;
    return AppSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _LabeledValue(
                  key: RidesWidgetKeys.activeBookingIdText,
                  label: l10n.kBookingId,
                  value: ticketId == null || ticketId.isEmpty
                      ? AppStrings.emptyValue
                      : ticketId,
                ),
              ),
              AppSpacing.hGapMd,
              Expanded(
                child: _LabeledValue(
                  key: RidesWidgetKeys.activeBookedOnText,
                  label: l10n.kBookedOn,
                  value: bookedAt == null
                      ? AppStrings.emptyValue
                      : context.pickupDateTime(bookedAt),
                  end: true,
                ),
              ),
            ],
          ),
          AppSpacing.vGapSmd,
          AppDetailRow(
            key: RidesWidgetKeys.activePickupTimeRow,
            label: l10n.kPickupTime,
            value: pickupAt == null
                ? AppStrings.emptyValue
                : context.pickupDateTime(pickupAt),
          ),
        ],
      ),
    );
  }
}

/// A small gray label over its value (Booking ID / Booked On).
class _LabeledValue extends StatelessWidget {
  const _LabeledValue({
    required this.label,
    required this.value,
    this.end = false,
    super.key,
  });

  final String label;
  final String value;

  /// Aligned to the end edge (the right column).
  final bool end;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return Column(
      crossAxisAlignment: end
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: text.bodySmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
        AppSpacing.vGapXs,
        Text(
          value,
          style: text.titleSmall,
          textAlign: end ? TextAlign.end : TextAlign.start,
        ),
      ],
    );
  }
}

/// Sends the ride's next step; Complete Ride asks first. Enroute and Start Ride
/// aren't sent until location and notifications are on.
class _StepButton extends StatelessWidget {
  const _StepButton();

  Future<void> _advance(BuildContext context, BookingStatus next) async {
    final progress = context.read<RideProgressCubit>();
    final trail = context.read<RideTrackingCubit>();
    if (next == BookingStatus.completed && !await _confirmComplete(context)) {
      return;
    }
    if (next.needsPermissions &&
        !await getIt<BaseDriverPermissionService>().ensureForRide()) {
      return;
    }
    // The ride may have moved on or left while a dialog was open.
    if (!context.mounted || progress.state.nextStep != next) return;
    await progress.advance(trail: trail.state.trail);
  }

  Future<bool> _confirmComplete(BuildContext context) {
    final l10n = context.l10n;
    return AppDialog.show(
      context,
      key: RidesWidgetKeys.completeTripDialog,
      icon: UniversalImage(path: Assets.svgs.completeTrip.path),
      title: l10n.kCompleteTrip,
      message: l10n.kCompleteTripMessage,
      confirmLabel: l10n.kYesComplete,
      confirmKey: RidesWidgetKeys.completeTripConfirmButton,
      tone: AppDialogTone.neutral,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RideProgressCubit, RideProgressState>(
        buildWhen: (a, b) =>
            a.nextStep != b.nextStep ||
            a.apiStatus != b.apiStatus ||
            a.ride != b.ride,
        builder: (context, state) {
          final next = state.nextStep;
          if (next == null) return const SizedBox.shrink();
          // Locked while a cancel is being sent (opposite action).
          Widget button({bool enabled = true}) =>
              BlocSelector<RideAssignmentCubit, RideAssignmentState, bool>(
                selector: (s) => s.apiStatus.isLoading,
                builder: (context, cancelling) => AppButton.primary(
                  key: RidesWidgetKeys.activeStepButton,
                  label: next.stepLabel(context.l10n),
                  isLoading: state.apiStatus.isLoading,
                  onPressed: enabled && !cancelling
                      ? () => _advance(context, next)
                      : null,
                ),
              );
          // Starting (Enroute) waits for the ride's start window.
          if (next != BookingStatus.enRoute) return button();
          return RideStartGate(
            ride: state.ride,
            hintKey: RidesWidgetKeys.activeStartAtText,
            builder: (_, canStart) => button(enabled: canStart),
          );
        },
      );
}

/// "Cancel" (red link) gives the ride up after a confirm.
class _CancelLink extends StatelessWidget {
  const _CancelLink();

  Future<void> _cancel(BuildContext context) async {
    final assignment = context.read<RideAssignmentCubit>();
    final ride = context.read<RideProgressCubit>().state.ride;
    if (!await confirmCancelRide(context)) return;
    await assignment.cancel(ride);
  }

  @override
  Widget build(BuildContext context) =>
      // Locked while the next step (start, arrive …) is being sent.
      BlocSelector<RideProgressCubit, RideProgressState, bool>(
        selector: (state) => state.apiStatus.isLoading,
        builder: (context, advancing) => CancelRideLink(
          linkKey: RidesWidgetKeys.activeCancelLink,
          label: context.l10n.kCancelRide,
          enabled: !advancing,
          onTap: () => _cancel(context),
        ),
      );
}
