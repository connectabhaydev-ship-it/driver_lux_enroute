import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../utils/utils.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// Month calendar (design: "Select Date & Time"): ‹ July 2025 › header,
/// Mon-first weekday names, the month's days with the neighbouring months'
/// days in gray, selected day = black rounded square. The screen / bloc holds
/// [month] and [selected].
///
/// ```dart
/// AppCalendar(
///   month: state.month,
///   selected: state.day,
///   firstDate: state.firstDate,
///   onMonthChanged: cubit.showMonth,
///   onSelected: cubit.selectDay,
/// )
/// ```
class AppCalendar extends StatelessWidget {
  const AppCalendar({
    required this.month,
    required this.onMonthChanged,
    required this.onSelected,
    this.selected,
    this.firstDate,
    this.lastDate,
    super.key,
  });

  /// Any day in the month shown.
  final DateTime month;
  final DateTime? selected;

  /// Days before / after these can't be picked; the arrows stop at their
  /// months.
  final DateTime? firstDate;
  final DateTime? lastDate;

  /// Called with the first day of the month to show.
  final ValueChanged<DateTime> onMonthChanged;
  final ValueChanged<DateTime> onSelected;

  static const int _daysPerWeek = DateTime.daysPerWeek;

  /// A known Monday, to name the weekdays in the current locale.
  static final DateTime _monday = DateTime(2024);

  @override
  Widget build(BuildContext context) {
    final shown = DateTime(month.year, month.month);
    final (first, last) = (firstDate, lastDate);
    final canGoBack =
        first == null || shown.isAfter(DateTime(first.year, first.month));
    final canGoNext =
        last == null || DateTime(last.year, last.month).isAfter(shown);

    // Grid starts on the Monday on or before the 1st.
    final leading = shown.weekday - DateTime.monday;
    final days = DateUtils.getDaysInMonth(shown.year, shown.month);
    final weeks = ((leading + days) / _daysPerWeek).ceil();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _MonthArrow(
              key: CommonWidgetKeys.calendarPreviousMonthButton,
              next: false,
              onTap: canGoBack
                  ? () => onMonthChanged(DateTime(shown.year, shown.month - 1))
                  : null,
            ),
            Expanded(
              child: Text(
                DateTimeUtils.format(shown, 'MMMM y'),
                key: CommonWidgetKeys.calendarMonthText,
                textAlign: TextAlign.center,
                style: context.text.titleMedium,
              ),
            ),
            _MonthArrow(
              key: CommonWidgetKeys.calendarNextMonthButton,
              next: true,
              onTap: canGoNext
                  ? () => onMonthChanged(DateTime(shown.year, shown.month + 1))
                  : null,
            ),
          ],
        ),
        AppSpacing.vGapMd,
        Row(
          children: [
            for (var i = 0; i < _daysPerWeek; i++)
              Expanded(
                child: Text(
                  DateTimeUtils.format(
                    DateTime(_monday.year, _monday.month, _monday.day + i),
                    'EEE',
                  ),
                  textAlign: TextAlign.center,
                  style: context.text.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        for (var week = 0; week < weeks; week++)
          Row(
            children: [
              for (var i = 0; i < _daysPerWeek; i++)
                Expanded(
                  child: _day(
                    DateTime(
                      shown.year,
                      shown.month,
                      1 - leading + week * _daysPerWeek + i,
                    ),
                    shown,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _day(DateTime day, DateTime shown) {
    final inMonth = day.month == shown.month;
    final (first, last) = (firstDate, lastDate);
    final enabled =
        inMonth &&
        (first == null || !day.isBefore(DateUtils.dateOnly(first))) &&
        (last == null || !day.isAfter(DateUtils.dateOnly(last)));
    return _CalendarDay(
      key: inMonth
          ? CommonWidgetKeys.calendarDay(
              DateTimeUtils.format(day, 'yyyy-MM-dd'),
            )
          : null,
      day: day,
      enabled: enabled,
      selected: inMonth && DateUtils.isSameDay(day, selected),
      onTap: enabled ? () => onSelected(day) : null,
    );
  }
}

/// One day: black rounded square when selected, gray when it can't be picked.
class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.enabled,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final DateTime day;
  final bool enabled;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: AppSpacing.vSm,
      child: Center(
        child: Semantics(
          selected: selected,
          child: PressableContainer(
            onTap: onTap,
            child: AnimatedContainer(
              duration: AppMotion.fast,
              width: AppSizes.calendarDay,
              height: AppSizes.calendarDay,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: selected ? colors.primary : colors.surface,
                borderRadius: AppRadius.rSm,
              ),
              child: Text(
                day.day.toString(),
                style: context.text.bodyLarge?.copyWith(
                  color: selected
                      ? colors.onPrimary
                      : enabled
                      ? colors.onSurface
                      : colors.outline,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ‹ / › month arrow; faded when the month can't change that way.
class _MonthArrow extends StatelessWidget {
  const _MonthArrow({required this.next, required this.onTap, super.key});

  final bool next;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Opacity(
      opacity: onTap == null ? AppOpacity.disabledContent : 1,
      child: PressableContainer(
        onTap: onTap,
        tooltip: next ? l10n.kNextMonth : l10n.kPreviousMonth,
        child: Padding(
          padding: AppSpacing.allSm,
          child: Transform.flip(
            flipX: next == isRtl,
            child: UniversalImage(
              path: Assets.svgs.arrowRight.path,
              width: AppSizes.iconXs,
              height: AppSizes.iconXs,
              color: context.colors.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
