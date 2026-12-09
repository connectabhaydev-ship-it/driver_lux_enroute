import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/location_service/base_location_service.dart';
import '../../../../core/services/location_service/geo_point.dart';
import '../../../../core/utils/url_launcher_utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../chat/presentation/args/chat_args.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../domain/entities/ride.dart';
import '../args/ride_args.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../bloc/ride_progress/ride_progress_cubit.dart';
import '../bloc/ride_route/ride_route_cubit.dart';
import '../bloc/ride_tracking/ride_tracking_cubit.dart';
import '../widgets/cancel_ride_dialog.dart';
import '../widgets/ride_assignment_listener.dart';
import '../widgets/ride_rider_header.dart';
import '../widgets/ride_route_map.dart';
import '../widgets/ride_watch.dart';
import 'rate_rider_screen.dart';
import 'upcoming_rides_screen.dart';

/// Active Ride: full-bleed map (route, pins and the driver's position) with
/// the ride in a sheet: title, rider (call), booking ID, booked on, pickup
/// time, route and one button for the next step — Enroute → Arrived →
/// Start Trip → Complete Trip (after a confirm). "Cancel" gives the ride up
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
  static const String routeName = '${UpcomingRidesScreen.routeName}/$path';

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

  /// The map, so the focus button above the sheet can move its camera.
  final _mapKey = GlobalKey<AppMapState>();

  @override
  void dispose() {
    _sheetExtent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tracking = context.read<RideTrackingCubit>();
    return Scaffold(
      key: RidesWidgetKeys.activePage,
      body: Stack(
        children: [
          Positioned.fill(child: _ActiveRideMap(mapKey: _mapKey)),
          SafeArea(
            bottom: false,
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  // Back (left) and my-location (right) over the map, just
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
                      children: [
                        AppCircleButton.back(onTap: () => context.pop()),
                        MapFocusButton(
                          onTap: () => unawaited(
                            _mapKey.currentState?.focusOn(
                              () async =>
                                  tracking.state.position ??
                                  await getIt<BaseLocationService>()
                                      .currentLocation(),
                            ),
                          ),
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
    );
  }
}

/// The route with its pins and the driver's position, kept clear of the
/// resting sheet. The route is the cached pickup → drop-off one (no
/// directions call per position), fetched again when a push moves an end.
class _ActiveRideMap extends StatelessWidget {
  const _ActiveRideMap({required this.mapKey});

  final GlobalKey<AppMapState> mapKey;

  @override
  Widget build(BuildContext context) {
    final ride = context.read<RideProgressCubit>().state.ride;
    return BlocProvider(
      create: (_) =>
          getIt<RideRouteCubit>(param1: ride.id)
            ..load(ride.pickupLocation, ride.dropOffLocation),
      child: BlocListener<RideProgressCubit, RideProgressState>(
        listenWhen: (a, b) =>
            a.ride.pickupLocation != b.ride.pickupLocation ||
            a.ride.dropOffLocation != b.ride.dropOffLocation,
        listener: (context, state) => unawaited(
          context.read<RideRouteCubit>().load(
            state.ride.pickupLocation,
            state.ride.dropOffLocation,
          ),
        ),
        child: _mapLayout(),
      ),
    );
  }

  /// The map: rebuilt when the route or the driver's position changes; the
  /// pins follow the ride (a new route comes with every moved end).
  Widget _mapLayout() => LayoutBuilder(
    builder: (context, constraints) {
      final top = MediaQuery.paddingOf(context).top;
      final padding = EdgeInsets.only(
        top: top,
        bottom: (constraints.maxHeight - top) * AppSizes.draggableSheetInitial,
      );
      return BlocBuilder<RideRouteCubit, RideRouteState>(
        builder: (context, route) =>
            BlocSelector<RideTrackingCubit, RideTrackingState, GeoPoint?>(
              selector: (state) => state.position,
              builder: (context, position) => KeyedSubtree(
                key: RidesWidgetKeys.activeMap,
                child: AppMap(
                  key: mapKey,
                  initialTarget: position,
                  markers: [
                    ...rideMarkers(
                      context,
                      context.read<RideProgressCubit>().state.ride,
                    ),
                    if (position != null)
                      AppMapMarker(
                        point: position,
                        type: AppMapMarkerType.location,
                      ),
                  ],
                  route: route.points,
                  padding: padding,
                ),
              ),
            ),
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
            AppSpacing.vGapLg,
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
                actions: [
                  if (rider.id case final riderId?)
                    AppCircleButton(
                      key: RidesWidgetKeys.activeChatButton,
                      icon: UniversalImage(path: Assets.svgs.message.path),
                      semanticLabel: l10n.kChatWithRider,
                      onTap: () => context.push(
                        ChatScreen.routeName,
                        extra: ChatArgs(
                          peerId: riderId,
                          name: rider.firstName,
                          imageUrl: rider.profilePicUrl,
                        ),
                      ),
                    ),
                  if (rider.mobile case final mobile? when mobile.isNotEmpty)
                    AppCircleButton(
                      key: RidesWidgetKeys.activeCallButton,
                      icon: UniversalImage(path: Assets.svgs.call.path),
                      semanticLabel: l10n.kCallRider,
                      onTap: () => _call(context, mobile),
                    ),
                ],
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
            AppSpacing.vGapLg,
            const _StepButton(),
            if (ride.tripStatus?.canCancel ?? false) ...[
              AppSpacing.vGapMd,
              const _CancelLink(),
            ],
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }

  Future<void> _call(BuildContext context, String mobile) async {
    final message = context.l10n.kCouldNotCall;
    if (!await UrlLauncherUtils.open('tel:$mobile')) {
      alertService.showErrorMessage(message);
    }
  }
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

/// Sends the ride's next step; Complete Trip asks first.
class _StepButton extends StatelessWidget {
  const _StepButton();

  Future<void> _advance(BuildContext context, BookingStatus next) async {
    final progress = context.read<RideProgressCubit>();
    final trail = context.read<RideTrackingCubit>();
    if (next == BookingStatus.completed && !await _confirmComplete(context)) {
      return;
    }
    await progress.advance(trail: trail.state.trail);
  }

  Future<bool> _confirmComplete(BuildContext context) {
    final l10n = context.l10n;
    return AppDialog.show(
      context,
      key: RidesWidgetKeys.completeTripDialog,
      title: l10n.kCompleteTrip,
      message: l10n.kCompleteTripMessage,
      confirmLabel: l10n.kYesComplete,
      confirmKey: RidesWidgetKeys.completeTripConfirmButton,
      tone: AppDialogTone.accent,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<RideProgressCubit, RideProgressState>(
        buildWhen: (a, b) =>
            a.nextStep != b.nextStep || a.apiStatus != b.apiStatus,
        builder: (context, state) {
          final next = state.nextStep;
          if (next == null) return const SizedBox.shrink();
          return AppButton.primary(
            key: RidesWidgetKeys.activeStepButton,
            label: next.stepLabel(context.l10n),
            isLoading: state.apiStatus.isLoading,
            onPressed: () => _advance(context, next),
          );
        },
      );
}

/// "Cancel" (yellow link) gives the ride up after a confirm.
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
      BlocSelector<RideAssignmentCubit, RideAssignmentState, bool>(
        selector: (state) => state.apiStatus.isLoading,
        builder: (context, cancelling) => Center(
          child: cancelling
              ? const AppLoadingIndicator(size: AppLoadingSize.small)
              : AppTextLink(
                  key: RidesWidgetKeys.activeCancelLink,
                  text: context.l10n.kCancel,
                  onTap: () => _cancel(context),
                ),
        ),
      );
}
