import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/localization/l10n/app_localizations.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../rides/domain/entities/ride.dart';
import '../../../rides/presentation/bloc/ride_list/ride_list_cubit.dart';
import '../../../rides/presentation/bloc/upcoming_rides/upcoming_rides_cubit.dart';
import '../../../rides/presentation/widgets/open_upcoming_ride.dart';

/// Card floating over every dashboard tab while a ride is under way
/// ([RideListState.underway]: on the way, arrived or on trip); a tap opens
/// Active Ride. Several rides form a carousel, as in the customer app. Takes no space when there is none.
class OnTripCards extends StatelessWidget {
  const OnTripCards({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<UpcomingRidesCubit, RideListState>(
        buildWhen: (a, b) => !listEquals(a.underway, b.underway),
        builder: (context, state) {
          final rides = state.underway;
          if (rides.isEmpty) return const SizedBox.shrink();
          return EntranceAnimation(
            child: rides.length == 1
                ? _OnTripCard(ride: rides.single).withCardGaps(last: true)
                // A ride added or finished starts the carousel afresh.
                : _OnTripCarousel(
                    key: ValueKey(rides.map((r) => r.id).join(',')),
                    rides: rides,
                  ),
          );
        },
      );
}

extension on Widget {
  /// Space around a card, inside the carousel page so its shadow isn't cut.
  /// Only the [last] (single) card has an end gap: in the carousel the next
  /// card's start gap separates the two.
  Widget withCardGaps({bool last = false}) => Padding(
    padding: EdgeInsetsDirectional.only(
      start: AppSpacing.screenHorizontal,
      end: last ? AppSpacing.screenHorizontal : AppSpacing.none,
      top: AppSpacing.sm,
      bottom: AppSpacing.md,
    ),
    child: this,
  );
}

/// One page per ride: the next card peeks in at the end, it loops, and it
/// moves on every [AppMotion.carouselInterval] unless it is being touched,
/// is covered by another screen, or the user asked for less motion.
class _OnTripCarousel extends StatefulWidget {
  const _OnTripCarousel({required this.rides, super.key});

  final List<Ride> rides;

  @override
  State<_OnTripCarousel> createState() => _OnTripCarouselState();
}

class _OnTripCarouselState extends State<_OnTripCarousel> {
  /// Loops before the first page, so it can be swiped back too.
  static const _loopStart = 50;

  late final _controller = PageController(
    viewportFraction: AppSizes.carouselPageFraction,
    initialPage: _loopStart * _count,
  );
  Timer? _autoSlide;
  bool _canAutoSlide = false;

  int get _count => widget.rides.length;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _canAutoSlide =
        TickerMode.valuesOf(context).enabled &&
        !MediaQuery.disableAnimationsOf(context) &&
        !MediaQuery.accessibleNavigationOf(context);
    _restartAutoSlide();
  }

  @override
  void dispose() {
    _autoSlide?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _restartAutoSlide() {
    _autoSlide?.cancel();
    if (!_canAutoSlide) return;
    _autoSlide = Timer.periodic(AppMotion.carouselInterval, (_) {
      if (!_controller.hasClients) return;
      unawaited(
        _controller.nextPage(
          duration: AppMotion.slow,
          curve: AppMotion.standard,
        ),
      );
    });
  }

  /// No auto slide from the start of a drag until it has settled; then the
  /// wait starts over.
  bool _onScroll(ScrollNotification notification) {
    if (notification is ScrollStartNotification &&
        notification.dragDetails != null) {
      _autoSlide?.cancel();
    } else if (notification is ScrollEndNotification) {
      _restartAutoSlide();
      WidgetsBinding.instance.addPostFrameCallback((_) => _recentre());
    }
    return false;
  }

  /// Back to the same ride's page near [_loopStart], so swiping back never
  /// reaches the first page. The card shown doesn't change.
  void _recentre() {
    if (!mounted || !_controller.hasClients) return;
    if (_controller.position.isScrollingNotifier.value) return;
    final page = _controller.page?.round();
    if (page == null) return;
    final target = _loopStart * _count + page % _count;
    if (page != target) _controller.jumpToPage(target);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // A PageView can't size itself: invisible copies of the cards give the
      // carousel the height of the tallest one (hidden from screen readers).
      for (final ride in widget.rides)
        ExcludeSemantics(
          child: Visibility.maintain(
            visible: false,
            child: FractionallySizedBox(
              widthFactor: AppSizes.carouselPageFraction,
              child: _OnTripCard(ride: ride, keyed: false).withCardGaps(),
            ),
          ),
        ),
      Positioned.fill(
        child: NotificationListener<ScrollNotification>(
          onNotification: _onScroll,
          child: PageView.builder(
            key: DashboardWidgetKeys.onTripCarousel,
            controller: _controller,
            padEnds: false,
            itemBuilder: (_, page) => Align(
              alignment: Alignment.bottomCenter,
              child: _OnTripCard(ride: widget.rides[page % _count])
                  .withCardGaps(),
            ),
          ),
        ),
      ),
    ],
  );
}

/// Dark "live ride" card, as in the customer app: car image (when the ride
/// has one), status, where the ride goes (pickup for hourly rides),
/// vehicle · type, and an elevated dark arrow box.
class _OnTripCard extends StatelessWidget {
  const _OnTripCard({required this.ride, this.keyed = true});

  final Ride ride;

  /// Off for the carousel's invisible sizing copies.
  final bool keyed;

  /// "Pickup / Drop Off", "Hourly · 3 hours" ("Hourly Ride" without hours).
  String _typeLabel(AppLocalizations l10n, BookingType type) {
    if (!type.isHourly) return type.label(l10n);
    final hours = ride.fare.bookedHours?.round() ?? 0;
    return hours > 0 ? l10n.kHourlyRideHours(hours) : type.requestTitle(l10n);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final l10n = context.l10n;
    final type = ride.type;
    final imageUrl = ride.vehicle?.imageUrl;
    final onCard = colors.onInverseSurface;
    final dropOff = ride.dropOff ?? '';
    final address = (type?.isHourly ?? false) || dropOff.isEmpty
        ? ride.pickup ?? AppStrings.emptyValue
        : dropOff;
    final details = [
      if (ride.vehicle?.name case final name? when name.isNotEmpty) name,
      if (type != null) _typeLabel(l10n, type),
    ].join(' ${AppStrings.dotSeparator} ');
    return PressableContainer(
      key: keyed ? DashboardWidgetKeys.onTripCard(ride.id) : null,
      onTap: () => context.openUnderwayRide(ride),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.inverseSurface,
          borderRadius: AppRadius.tripCard,
          boxShadow: AppElevation.shadows(AppElevation.level3, colors.shadow),
        ),
        child: Row(
          children: [
            // No box when the ride has no car image; the text moves left.
            if (imageUrl != null && imageUrl.isNotEmpty) ...[
              AppIconBox(
                size: AppSizes.avatarLg,
                elevated: false,
                child: UniversalImage.network(imageUrl, fit: BoxFit.contain),
              ),
              AppSpacing.hGapSmd,
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Yellow: the status tone can be black, unreadable here.
                  if (ride.tripStatus case final status?) ...[
                    Text(
                      status.label(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(color: colors.tertiary),
                    ),
                    AppSpacing.vGapXxs,
                  ],
                  Text(
                    key: keyed
                        ? DashboardWidgetKeys.onTripRoute(ride.id)
                        : null,
                    address,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(color: onCard),
                  ),
                  if (details.isNotEmpty) ...[
                    AppSpacing.vGapXxs,
                    Text(
                      key: keyed
                          ? DashboardWidgetKeys.onTripBookingType(ride.id)
                          : null,
                      details,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelSmall?.copyWith(
                        color: onCard.withValues(
                          alpha: AppOpacity.mediumEmphasis,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            AppSpacing.hGapSm,
            // Dark rounded box lifted off the card by its shadow, white chevron.
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.inverseSurface,
                borderRadius: AppRadius.card,
                boxShadow: AppElevation.shadows(
                  AppElevation.level3,
                  colors.shadow,
                ),
              ),
              child: UniversalImage(
                path: Assets.svgs.arrowRight.path,
                height: AppSizes.iconXs,
                color: onCard,
              ).withPadding(AppSpacing.allSm),
            ),
          ],
        ).withPadding(AppSpacing.allSmd),
      ),
    );
  }
}
