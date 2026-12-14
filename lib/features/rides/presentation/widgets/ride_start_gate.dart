import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../domain/entities/ride.dart';

/// Builds the start button ([builder] gets whether the ride can be started
/// now) and, while it can't, "You can start at 1:30 PM" under it. Enables
/// itself at the allowed time when the screen stays open.
class RideStartGate extends StatefulWidget {
  const RideStartGate({
    required this.ride,
    required this.builder,
    this.hintKey,
    super.key,
  });

  final Ride ride;
  final Widget Function(BuildContext context, bool canStart) builder;

  /// Key of the "You can start at …" text (Appium).
  final Key? hintKey;

  @override
  State<RideStartGate> createState() => _RideStartGateState();
}

class _RideStartGateState extends State<RideStartGate> {
  late final ValueNotifier<bool> _canStart = ValueNotifier(false);
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _watch();
  }

  @override
  void didUpdateWidget(RideStartGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ride != widget.ride) _watch();
  }

  /// Checks the ride now and, if it's too early, again at the allowed time.
  void _watch() {
    _timer?.cancel();
    final now = DateTime.now();
    _canStart.value = widget.ride.canStartAt(now);
    final at = widget.ride.startAllowedAt;
    if (_canStart.value || at == null) return;
    _timer = Timer(at.difference(now), () => _canStart.value = true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _canStart.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: _canStart,
    builder: (context, canStart, _) {
      final at = widget.ride.startAllowedAt;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          widget.builder(context, canStart),
          if (!canStart && at != null) ...[
            AppSpacing.vGapSm,
            Text(
              context.l10n.kRideStartsAt(context.dayAwareTime(at)),
              key: widget.hintKey,
              textAlign: TextAlign.center,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.outline,
              ),
            ),
          ],
        ],
      );
    },
  );
}
