import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/earnings_week.dart';

/// What Earnings is showing: the selected week's dates, the applied status
/// filter and the week's payout status. Tapping opens the filters.
class EarningsWeekSummary extends StatelessWidget {
  const EarningsWeekSummary({
    required this.week,
    required this.filter,
    required this.onTap,
    super.key,
  });

  final EarningsWeek week;
  final EarningsFilter filter;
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
    final text = context.text;
    final status = week.status;
    return PressableContainer(
      onTap: onTap,
      child: AppSectionCard(
        color: context.colors.surface,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label(week),
                    key: EarningsWidgetKeys.selectedWeekText,
                    style: text.labelLarge,
                  ),
                  AppSpacing.vGapXxs,
                  Text(
                    l10n.kFilterValue(filter.label(l10n)),
                    key: EarningsWidgetKeys.selectedFilterText,
                    style: text.bodySmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (status != null) ...[
              AppSpacing.hGapSm,
              AppToneBadge(
                key: EarningsWidgetKeys.weekStatusBadge,
                label: status.label(l10n),
                tone: status.tone,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
