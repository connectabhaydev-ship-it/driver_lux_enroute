import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/earnings_week.dart';
import 'earnings_banner.dart';

/// What the [EarningsBanner] total is for, on its black card: the selected
/// week's dates and its payout status. Tapping opens the week picker.
class EarningsWeekSummary extends StatelessWidget {
  const EarningsWeekSummary({
    required this.week,
    required this.onTap,
    super.key,
  });

  final EarningsWeek week;
  final VoidCallback onTap;

  /// The week as shown to the driver: `Sep 28 – Oct 4, 2026`, else the API's
  /// text when its dates couldn't be read.
  static String label(EarningsWeek week) {
    final (start, end) = (week.startsOn, week.endsOn);
    return start == null || end == null
        ? week.weekString
        : DateTimeUtils.formatDayRange(start, end);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final text = context.text;
    final status = week.status;
    return PressableContainer(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label(week),
            key: EarningsWidgetKeys.selectedWeekText,
            style: text.labelMedium?.copyWith(color: colors.tertiary),
          ),
          AppSpacing.vGapXxs,
          if (status != null)
            // Shrinks rather than overflows with large text.
            FittedBox(
              fit: BoxFit.scaleDown,
              child: AppToneBadge(
                key: EarningsWidgetKeys.weekStatusBadge,
                label: status.label(l10n),
                tone: status.tone,
                // Solid: the light tint is unreadable on black.
                filled: true,
              ),
            ),
        ],
      ),
    );
  }
}
