import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../../domain/entities/ride_update.dart';
import '../bloc/ride_assignment/ride_assignment_cubit.dart';
import '../bloc/ride_watch/ride_watch_cubit.dart';
import 'cancel_ride_dialog.dart';
import 'decline_ride_link.dart';
import 'ride_assignment_listener.dart';
import 'ride_offer_countdown.dart';
import 'ride_vehicle_row.dart';
import 'ride_watch.dart';

/// A new ride offer over any screen: vehicle and fare, then pickup time,
/// earning and route, the time left to answer, Accept and a red Reject link
/// (after a confirm). The ✕, back or a tap outside closes it
/// without answering (the offer stays in Upcoming Rides), except while an
/// answer is being sent. It closes by itself when the offer expires or is
/// taken away. Shown by `RideOfferGate`.
class RideOfferDialog extends StatelessWidget {
  const RideOfferDialog({
    required this.ride,
    required this.onAnswer,
    required this.onError,
    super.key,
  });

  final Ride ride;

  /// The driver's answer, once the server took it.
  final ValueChanged<RideAssignmentState> onAnswer;

  /// The answer failed (already toasted); the dialog stays open.
  final VoidCallback onError;

  /// Completes when the dialog closes, answered or not.
  static Future<void> show(
    BuildContext context, {
    required Ride ride,
    required ValueChanged<RideAssignmentState> onAnswer,
    required VoidCallback onError,
  }) => showDialog<void>(
    context: context,
    builder: (_) => RideOfferDialog(
      key: RidesWidgetKeys.offerDialog,
      ride: ride,
      onAnswer: onAnswer,
      onError: onError,
    ),
  );

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => getIt<RideAssignmentCubit>()),
      BlocProvider(create: (_) => getIt<RideWatchCubit>(param1: ride)),
    ],
    child: _RideOfferView(onAnswer: onAnswer, onError: onError),
  );
}

class _RideOfferView extends StatefulWidget {
  const _RideOfferView({required this.onAnswer, required this.onError});

  final ValueChanged<RideAssignmentState> onAnswer;
  final VoidCallback onError;

  @override
  State<_RideOfferView> createState() => _RideOfferViewState();
}

class _RideOfferViewState extends State<_RideOfferView> {
  Timer? _expiry;

  /// The last answer failed and said why: closing needs no second toast.
  bool _failed = false;

  Ride get _ride => context.read<RideWatchCubit>().state.ride;

  bool get _sending =>
      context.read<RideAssignmentCubit>().state.apiStatus.isLoading;

  @override
  void initState() {
    super.initState();
    _scheduleExpiry();
  }

  @override
  void dispose() {
    _expiry?.cancel();
    super.dispose();
  }

  /// Only without offer timing: [RideOfferCountdown] reports the end itself.
  void _scheduleExpiry() {
    _expiry?.cancel();
    final expiresAt = _ride.dispatch.offerEndsAt;
    if (expiresAt == null || _ride.dispatch.offer != null) return;
    _expiry = Timer(expiresAt.difference(DateTime.now()), _onExpired);
  }

  void _onExpired() {
    // The server decides on an answer already on its way.
    if (!_sending) _closeGone(RideRemoved(_ride.id, RideRemovalReason.expired));
  }

  void _onWatch(BuildContext context, RideWatchState state) {
    if (state.removed case final removed?) {
      _closeGone(removed);
    } else if (!state.ride.isRequest) {
      _close();
    } else {
      _scheduleExpiry();
    }
  }

  void _onError() {
    _failed = true;
    widget.onError();
    if (!_ride.isOpenRequest) _close();
  }

  Future<void> _reject() async {
    if (!await confirmRejectRide(context)) return;
    // The offer may have gone while the confirm dialog was open.
    if (!mounted) return;
    await context.read<RideAssignmentCubit>().reject(_ride);
  }

  /// Closes because the offer is gone, saying why.
  void _closeGone(RideRemoved removed) {
    if (_close() && !_failed) {
      alertService.showAlert(removed.notice(context.l10n));
    }
  }

  /// Closes this dialog only, also when another route (the reject confirm, a
  /// chat opened from a push) is above it. False when it's already closing.
  bool _close() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return false;
    final navigator = Navigator.of(context);
    route.isCurrent ? navigator.pop() : navigator.removeRoute(route);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return RideAssignmentListener(
      onSuccess: (answer) {
        widget.onAnswer(answer);
        _close();
      },
      onError: _onError,
      announceOfferGone: false,
      child: BlocSelector<RideAssignmentCubit, RideAssignmentState, bool>(
        selector: (state) => state.apiStatus.isLoading,
        builder: (context, sending) => PopScope(
          canPop: !sending,
          child: BlocConsumer<RideWatchCubit, RideWatchState>(
            listener: _onWatch,
            buildWhen: (a, b) => a.ride != b.ride,
            builder: (context, state) => AppDialogFrame(
              title: l10n.kNewRideRequestTitle,
              message: (state.ride.type ?? BookingType.pointToPoint)
                  .requestTitle(l10n),
              compact: true,
              closeKey: RidesWidgetKeys.offerCloseButton,
              onClose: () {
                if (!_sending) _close();
              },
              // Always in sight, however long the details are.
              footer: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.ride.dispatch.offer case final offer?) ...[
                    RideOfferCountdown(
                      offer: offer,
                      textKey: RidesWidgetKeys.offerCountdownText,
                      onExpired: _onExpired,
                    ),
                    AppSpacing.vGapMd,
                  ],
                  _buttons(),
                ],
              ),
              child: _OfferDetails(ride: state.ride),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buttons() =>
      BlocSelector<RideAssignmentCubit, RideAssignmentState, DriverStatus?>(
        selector: (state) => state.apiStatus.isLoading ? state.action : null,
        builder: (context, sending) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton.success(
              key: RidesWidgetKeys.offerAcceptButton,
              label: context.l10n.kAccept,
              isLoading: sending == DriverStatus.accept,
              onPressed: sending == null
                  ? () => context.read<RideAssignmentCubit>().accept(_ride)
                  : null,
            ),
            DeclineRideLink(
              linkKey: RidesWidgetKeys.offerRejectButton,
              label: context.l10n.kReject,
              loading: sending == DriverStatus.reject,
              onTap: sending == null ? _reject : null,
            ),
          ],
        ),
      );
}

/// What the driver needs to decide: the vehicle and fare on top, then one
/// card with the pickup time, earning and route.
class _OfferDetails extends StatelessWidget {
  const _OfferDetails({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final earning = ride.driverAmount;
    final vehicle = ride.vehicle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vehicle != null) ...[
          AppSectionCard(
            child: RideVehicleRow(
              key: RidesWidgetKeys.offerVehicleRow,
              name: vehicle.name ?? AppStrings.emptyValue,
              imageUrl: vehicle.imageUrl,
              fare: ride.fareTotal,
              currencyCode: ride.currencyCode,
              minutes: ride.tripMinutes,
              miles: ride.tripMiles,
              compact: true,
            ),
          ),
          AppSpacing.vGapMd,
        ],
        RouteCard(
          key: RidesWidgetKeys.offerRouteBox,
          pickup: ride.pickup ?? AppStrings.emptyValue,
          dropOff: ride.dropOff,
          addressMaxLines: AppConstants.addressPreviewMaxLines,
          header: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                switch (ride.shownAt) {
                  final at? => context.pickupDateTime(at),
                  null => AppStrings.emptyValue,
                },
                key: RidesWidgetKeys.offerDateTimeText,
                style: context.text.titleMedium,
              ),
              if (earning != null && earning > 0) ...[
                AppSpacing.vGapXs,
                AppDetailRow(
                  key: RidesWidgetKeys.offerEarningRow,
                  emphasized: true,
                  label: context.l10n.kYourEarning,
                  value: CurrencyUtils.format(
                    earning,
                    currencyCode: ride.currencyCode,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
