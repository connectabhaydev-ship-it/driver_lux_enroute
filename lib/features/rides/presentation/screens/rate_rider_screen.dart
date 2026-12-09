import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/ride.dart';
import '../bloc/rate_rider/rate_rider_cubit.dart';
import '../widgets/ride_rider_header.dart';
import 'upcoming_rides_screen.dart';

/// Rate Rider, after Complete Trip (Review design, reworded for the
/// driver): "Your ride is complete!", booked on, stars, the rider and
/// optional feedback; Submit, or Skip in the app bar. The driver API has no
/// tip and no question chips, so the design's "Tip for Driver" is left
/// out. Either way it ends on Upcoming Rides.
class RateRiderScreen extends StatelessWidget {
  const RateRiderScreen({required this.ride, super.key});

  final Ride ride;

  static const String path = 'rate';
  static const String routeName = '${UpcomingRidesScreen.routeName}/$path';

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<RateRiderCubit>(param1: ride),
    child: _RateRiderView(ride: ride),
  );
}

class _RateRiderView extends StatefulWidget {
  const _RateRiderView({required this.ride});

  final Ride ride;

  @override
  State<_RateRiderView> createState() => _RateRiderViewState();
}

class _RateRiderViewState extends State<_RateRiderView> {
  final _remarksController = TextEditingController();
  final _remarksFocus = FocusNode();

  @override
  void dispose() {
    _remarksController.dispose();
    _remarksFocus.dispose();
    super.dispose();
  }

  void _onSent(BuildContext context, RateRiderState state) {
    if (state.apiStatus.isError) {
      if (state.errorMessage case final message?) {
        alertService.showErrorMessage(message);
      }
      return;
    }
    if (!state.apiStatus.isSuccess) return;
    // Skip needs no toast; a rating thanks the driver.
    if (!state.skipped) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kRatingSubmitted : message,
      );
    }
    context.go(UpcomingRidesScreen.routeName);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<RateRiderCubit>();
    final rider = widget.ride.rider;
    return BlocListener<RateRiderCubit, RateRiderState>(
      listenWhen: (a, b) => a.apiStatus != b.apiStatus,
      listener: _onSent,
      child: AppScaffold(
        key: RidesWidgetKeys.ratePage,
        appBar: AppAppBar(
          actions: [
            BlocSelector<RateRiderCubit, RateRiderState, bool>(
              selector: (state) => state.apiStatus.isLoading,
              builder: (context, sending) => AppTextLink(
                key: RidesWidgetKeys.rateSkipLink,
                text: l10n.kSkip,
                onTap: sending ? null : cubit.skip,
              ),
            ),
          ],
        ),
        scrollable: true,
        bottomAction: BlocSelector<RateRiderCubit, RateRiderState, bool>(
          selector: (state) => state.apiStatus.isLoading && !state.skipped,
          builder: (context, submitting) => AppButton.primary(
            key: RidesWidgetKeys.rateSubmitButton,
            label: l10n.kSubmit,
            isLoading: submitting,
            onPressed: () {
              context.unfocus();
              cubit.submit(_remarksController.text);
            },
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.vGapSm,
            _CompleteCard(ride: widget.ride),
            if (rider != null) ...[
              AppSpacing.vGapLg,
              RideRiderHeader(
                key: RidesWidgetKeys.rateRiderHeader,
                rider: rider,
              ),
            ],
            AppSpacing.vGapLg,
            FieldTitle(l10n.kFeedbackTitle),
            CustomFormField(
              key: RidesWidgetKeys.rateRemarksField,
              controller: _remarksController,
              focusNode: _remarksFocus,
              maxLines: AppConstants.ratingRemarksLines,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}

/// The gray card: badge, "Your ride is complete!", booked on, message and
/// the stars.
class _CompleteCard extends StatelessWidget {
  const _CompleteCard({required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.text;
    final colors = context.colors;
    final bookedAt = ride.createdAt ?? ride.shownAt;
    return AppSectionCard(
      padding: AppSpacing.allLg,
      child: Column(
        children: [
          // TODO(icon): rating badge artwork (star with speed lines) in the
          // soft yellow circle.
          SizedBox.square(
            dimension: AppSizes.avatarXl,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color.alphaBlend(
                  colors.tertiary.withValues(alpha: AppOpacity.badgeTint),
                  colors.surface,
                ),
              ),
            ),
          ),
          AppSpacing.vGapLg,
          Text(
            l10n.kRideComplete,
            key: RidesWidgetKeys.rateTitleText,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          if (bookedAt != null) ...[
            AppSpacing.vGapSm,
            Text(
              l10n.kBookedOnDate(context.pickupDateTime(bookedAt)),
              key: RidesWidgetKeys.rateBookedOnText,
              style: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
          AppSpacing.vGapSm,
          Text(
            l10n.kRateRiderMessage,
            style: text.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          AppSpacing.vGapLg,
          BlocSelector<RateRiderCubit, RateRiderState, int>(
            selector: (state) => state.rating,
            builder: (context, rating) => AppRatingBar(
              key: RidesWidgetKeys.rateRatingBar,
              value: rating,
              onChanged: context.read<RateRiderCubit>().setRating,
            ),
          ),
        ],
      ),
    );
  }
}
