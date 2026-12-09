import 'package:material_ui/material_ui.dart';

import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../app_section_card.dart';
import '../pressable_container.dart';
import 'route_card.dart';

/// A ride in a list: the PICKUP / DROP-OFF card, then the pickup time (with
/// an optional [status] line under it) and a [trailing] widget (an amount, a
/// "Cancel ›" link), then an optional [footer] (e.g. Reject / Accept). Used by
/// Upcoming Rides, History and Earnings (same shape as the customer trip
/// card). Tappable when [onTap] is given.
class RideSummaryCard extends StatelessWidget {
  const RideSummaryCard({
    required this.pickup,
    this.dropOff,
    this.at,
    this.status,
    this.trailing,
    this.footer,
    this.onTap,
    super.key,
  });

  final String pickup;

  /// Null or empty for hourly rides (pickup only).
  final String? dropOff;

  /// The pickup time; null shows a dash.
  final DateTime? at;

  /// Shown under the time (e.g. an `AppStatusLabel`).
  final Widget? status;
  final Widget? trailing;

  /// Under the time row, full width (e.g. a ride request's buttons).
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final card = AppSectionCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RouteCard(
            pickup: pickup,
            dropOff: dropOff,
            onCard: true,
            addressMaxLines: AppConstants.addressPreviewMaxLines,
          ),
          AppSpacing.vGapSmd,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      switch (at) {
                        final at? => context.pickupDateTime(at),
                        null => AppStrings.emptyValue,
                      },
                      style: context.text.labelMedium?.copyWith(
                        color: colors.outline,
                      ),
                    ),
                    if (status case final status?) ...[
                      AppSpacing.vGapXxs,
                      status,
                    ],
                  ],
                ),
              ),
              if (trailing case final trailing?) ...[
                AppSpacing.hGapSm,
                trailing,
              ],
            ],
          ),
          if (footer case final footer?) ...[AppSpacing.vGapMd, footer],
        ],
      ),
    );
    final onTap = this.onTap;
    return onTap == null ? card : PressableContainer(onTap: onTap, child: card);
  }
}
