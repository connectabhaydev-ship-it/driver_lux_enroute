import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// Dot + text for a ride's [TripStatus], followed by an "Overdue" chip when
/// [overdue] (same as the customer's trip status label). Used by the ride
/// cards (Upcoming, History) and Ride Details.
class RideStatusLabel extends StatelessWidget {
  const RideStatusLabel({
    required this.status,
    this.style,
    this.overdue = false,
    this.labelKey,
    this.overdueKey,
    super.key,
  });

  final TripStatus status;

  /// Text style before the status colour; defaults to the label style.
  final TextStyle? style;

  /// The ride is still not started 15+ minutes after pickup
  /// (`Ride.showsOverdue`).
  final bool overdue;

  /// Keys of the status text and the "Overdue" chip (Appium).
  final Key? labelKey;
  final Key? overdueKey;

  @override
  Widget build(BuildContext context) {
    final label = AppStatusLabel(
      key: labelKey,
      text: status.label(context.l10n),
      tone: status.tone,
      style: style,
    );
    if (!overdue) return label;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.xxs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        label,
        AppToneBadge(
          key: overdueKey,
          label: context.l10n.kOverdue,
          tone: AppTone.warning,
        ),
      ],
    );
  }
}
