import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/earnings_overview.dart';
import '../bloc/earnings_cubit.dart';
import '../bloc/earnings_state.dart';
import 'earnings_week_summary.dart';

/// Earnings filters: payout status (All / Pending / Paid) and the week.
/// Picks are a draft until "Apply filters"; a picked status loads its weeks
/// here without changing the screen. "Clear filters" resets at once.
class EarningsFilterSheet extends StatefulWidget {
  const EarningsFilterSheet({super.key});

  /// Opens the sheet on the screen's [EarningsCubit], on the root navigator
  /// so it covers the dashboard's bottom nav bar (the tab's own navigator
  /// sits under it).
  static Future<void> show(BuildContext context) {
    final cubit = context.read<EarningsCubit>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (_) => BlocProvider.value(
        value: cubit,
        child: const EarningsFilterSheet(key: EarningsWidgetKeys.filterSheet),
      ),
    );
  }

  @override
  State<EarningsFilterSheet> createState() => _EarningsFilterSheetState();
}

class _EarningsFilterSheetState extends State<EarningsFilterSheet> {
  /// Placeholder chips while a status's weeks load.
  static const int _placeholderWeeks = 4;

  // Visual-only drafts: nothing reads them until Apply.
  late final EarningsState _applied = context.read<EarningsCubit>().state;
  late final _status = ValueNotifier<EarningsFilter>(_applied.filter);

  /// Null = the status's latest week.
  late final _week = ValueNotifier<String?>(_applied.overview?.selectedWeek);

  @override
  void dispose() {
    _status.dispose();
    _week.dispose();
    super.dispose();
  }

  void _pickStatus(EarningsFilter status) {
    if (status == _status.value) return;
    _status.value = status;
    _week.value = null;
    context.read<EarningsCubit>().preload(status);
  }

  void _apply() {
    context.read<EarningsCubit>().applyFilters(
      _status.value,
      week: _week.value,
    );
    Navigator.of(context).pop();
  }

  void _clear() {
    context.read<EarningsCubit>().clearFilters();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The modal sheet theme draws the (small) drag handle above.
            Row(
              children: [
                Expanded(
                  child: Text(l10n.kFilter, style: context.text.titleMedium),
                ),
                // Only when a status or an older week is applied.
                if (!_applied.isDefaultFilter)
                  AppTextLink(
                    key: EarningsWidgetKeys.clearFiltersButton,
                    text: l10n.kClearFilters,
                    onTap: _clear,
                  ),
              ],
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kStatus),
            ValueListenableBuilder<EarningsFilter>(
              valueListenable: _status,
              builder: (_, status, _) => AppSegmentedControl<EarningsFilter>(
                key: EarningsWidgetKeys.statusSegmented,
                selected: status,
                onChanged: _pickStatus,
                segments: [
                  for (final f in EarningsFilter.values)
                    AppSegment(value: f, label: f.label(l10n), id: f.name),
                ],
              ),
            ),
            AppSpacing.vGapLg,
            FieldTitle(l10n.kWeek),
            ValueListenableBuilder<EarningsFilter>(
              valueListenable: _status,
              builder: (_, status, _) =>
                  BlocBuilder<EarningsCubit, EarningsState>(
                    buildWhen: (a, b) =>
                        a.overviews[status] != b.overviews[status] ||
                        a.loading.contains(status) !=
                            b.loading.contains(status),
                    builder: (context, state) =>
                        _weeks(state.overviews[status]),
                  ),
            ),
            AppSpacing.vGapXl,
            AppButton.primary(
              key: EarningsWidgetKeys.applyFiltersButton,
              label: l10n.kApplyFilters,
              onPressed: _apply,
            ),
          ],
        ),
      ),
    );
  }

  /// The status's week chips in one horizontal row (like the customer
  /// app's time slots); placeholders until its weeks load.
  Widget _weeks(EarningsOverview? overview) => SkeletonSwitcher(
    loading: overview == null,
    skeleton: _WeekRow(
      children: [
        for (var i = 0; i < _placeholderWeeks; i++)
          const AppChip(
            label: AppStrings.emptyValue,
            selected: false,
            onTap: null,
          ),
      ],
    ).skeletonize(),
    child: overview == null ? const SizedBox.shrink() : _loadedWeeks(overview),
  );

  Widget _loadedWeeks(EarningsOverview overview) {
    if (overview.weeks.isEmpty) {
      return Text(
        context.l10n.kNoWeeks,
        key: EarningsWidgetKeys.noWeeksText,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      );
    }
    return ValueListenableBuilder<String?>(
      valueListenable: _week,
      builder: (_, week, _) {
        final selected = week ?? overview.latestWeek;
        return _WeekRow(
          key: EarningsWidgetKeys.weekList,
          children: [
            for (final w in overview.weeks)
              _WeekChip(
                key: EarningsWidgetKeys.weekChip(w.weekString),
                label: EarningsWeekSummary.label(w),
                selected: w.weekString == selected,
                onTap: () => _week.value = w.weekString,
              ),
          ],
        );
      },
    );
  }
}

/// Chips side by side, all as wide as the widest. When they fit, they
/// stretch to share the full width; when they don't, the row scrolls
/// horizontally.
class _WeekRow extends StatelessWidget {
  const _WeekRow({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, constraints) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        // At least the sheet's width, so few chips fill it.
        constraints: BoxConstraints(minWidth: constraints.maxWidth),
        // The row's natural width (equal chips, sized by the widest), or the
        // minimum above when that's wider; a handful of chips, so cheap.
        child: IntrinsicWidth(
          child: Row(
            children: [
              for (final (i, chip) in children.indexed) ...[
                if (i > 0) AppSpacing.hGapSmd,
                Expanded(child: chip),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

/// A week chip that scrolls itself into view of the row when it is the
/// selected one: on open (jump) and when the selection changes (animated).
/// Same as the customer app's time slot chip.
class _WeekChip extends StatefulWidget {
  const _WeekChip({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_WeekChip> createState() => _WeekChipState();
}

class _WeekChipState extends State<_WeekChip> {
  @override
  void initState() {
    super.initState();
    if (widget.selected) _reveal(animate: false);
  }

  @override
  void didUpdateWidget(_WeekChip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) _reveal(animate: true);
  }

  /// Centres this chip in the week row only (not the sheet).
  void _reveal({required bool animate}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final box = context.findRenderObject();
      final scrollable = Scrollable.maybeOf(context, axis: Axis.horizontal);
      if (box == null || scrollable == null) return;
      final reduceMotion = MediaQuery.disableAnimationsOf(context);
      // Not awaited: a scroll the user interrupts needs no follow-up.
      unawaited(
        scrollable.position.ensureVisible(
          box,
          alignment: 0.5,
          duration: animate && !reduceMotion ? AppMotion.normal : Duration.zero,
          curve: AppMotion.standard,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) => AppChip(
    label: widget.label,
    selected: widget.selected,
    onTap: widget.onTap,
  );
}
