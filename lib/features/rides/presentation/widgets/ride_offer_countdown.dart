import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../domain/entities/ride_offer.dart';

/// Time left to answer [offer]: "Respond in 00:20" over a bar that empties,
/// green while most of the time is left, then yellow, then red
/// ([AppConstants.offerTimeWarningFraction], [AppConstants.offerTimeCriticalFraction]).
/// One look everywhere (ride offer dialog, request card, Ride Details). Calls [onExpired] once at zero. While [onExpired] is null (an answer is
/// being sent) the call waits until it is set again.
class RideOfferCountdown extends StatefulWidget {
  const RideOfferCountdown({
    required this.offer,
    required this.textKey,
    this.onExpired,
    super.key,
  });

  final RideOffer offer;

  /// Appium key of the text.
  final Key textKey;
  final VoidCallback? onExpired;

  @override
  State<RideOfferCountdown> createState() => _RideOfferCountdownState();
}

class _RideOfferCountdownState extends State<RideOfferCountdown> {
  late final ValueNotifier<int> _secondsLeft = ValueNotifier(_remaining());
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  bool _notified = false;

  @override
  void initState() {
    super.initState();
    // Timers stop while the app is suspended: read the clock again.
    _lifecycle = AppLifecycleListener(onResume: _sync);
    _start();
  }

  @override
  void didUpdateWidget(RideOfferCountdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.offer.endsAt != widget.offer.endsAt) {
      _notified = false;
      // After this frame: the notifier can't change during a build.
      _timer?.cancel();
      _timer = Timer(Duration.zero, _sync);
    } else if (oldWidget.onExpired == null && _secondsLeft.value <= 0) {
      _timer?.cancel();
      _timer = Timer(Duration.zero, _notifyExpired);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    _secondsLeft.dispose();
    super.dispose();
  }

  /// Whole seconds left, rounded up so zero means it really ended.
  int _remaining() {
    final millis = widget.offer.endsAt
        .difference(DateTime.now())
        .inMilliseconds;
    return millis <= 0 ? 0 : (millis / Duration.millisecondsPerSecond).ceil();
  }

  void _sync() {
    _secondsLeft.value = _remaining();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = _secondsLeft.value <= 0
        ? Timer(Duration.zero, _notifyExpired)
        : Timer.periodic(AppConstants.countdownTick, _tick);
  }

  void _tick(Timer timer) {
    _secondsLeft.value = _secondsLeft.value - 1;
    if (_secondsLeft.value > 0) return;
    timer.cancel();
    _notifyExpired();
  }

  void _notifyExpired() {
    final onExpired = widget.onExpired;
    if (_notified || onExpired == null) return;
    _notified = true;
    onExpired();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: _secondsLeft,
    builder: (context, seconds, _) {
      final total = widget.offer.durationSeconds;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.kRespondIn(DateTimeUtils.formatSeconds(seconds)),
            key: widget.textKey,
            textAlign: TextAlign.start,
            style: context.text.labelLarge,
          ),
          if (total > 0) ...[
            AppSpacing.vGapSm,
            _TimeLeftBar(fraction: (seconds / total).clamp(0, 1).toDouble()),
          ],
        ],
      );
    },
  );
}

/// The share of the offer's time still left, emptying towards the start.
class _TimeLeftBar extends StatelessWidget {
  const _TimeLeftBar({required this.fraction});

  final double fraction;

  /// Green, then yellow, then red as the time runs out.
  AppTone get _tone => fraction > AppConstants.offerTimeWarningFraction
      ? AppTone.success
      : fraction > AppConstants.offerTimeCriticalFraction
      ? AppTone.warning
      : AppTone.error;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ClipRRect(
      borderRadius: AppRadius.rFull,
      child: ColoredBox(
        color: colors.outlineVariant,
        child: SizedBox(
          height: AppSizes.offerTimeBarHeight,
          child: AnimatedFractionallySizedBox(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppMotion.normal,
            alignment: AlignmentDirectional.centerStart,
            widthFactor: fraction,
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppMotion.normal,
              color: _tone.color(colors),
            ),
          ),
        ),
      ),
    );
  }
}
