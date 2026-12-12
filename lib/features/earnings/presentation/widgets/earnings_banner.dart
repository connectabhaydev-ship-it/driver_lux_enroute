import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/motion/motion.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Black "Total Earnings" card with the money/car artwork on its
/// bottom-right, rising above the card (design: Earnings header). Grows with
/// its text.
class EarningsBanner extends StatelessWidget {
  const EarningsBanner({
    required this.total,
    required this.format,
    this.summary,
    this.loading = false,
    super.key,
  });

  /// The total; counts up from zero, then between weeks.
  final num total;

  /// Turns the total into text, e.g. `$600`.
  final String Function(num value) format;

  /// What the total is for, under "Weekly Earnings"; null without weeks.
  final Widget? summary;

  /// Shows pulsing dots in place of the amount while it loads.
  final bool loading;

  static const double _artWidth =
      AppSizes.earningsBannerArtHeight * AppSizes.earningsBannerArtAspectRatio;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // Full size on wide screens; on narrow ones the art shrinks (same
      // ratio) to its share of the width, so the text isn't squeezed.
      final artWidth = math.min(
        _artWidth,
        constraints.maxWidth * AppSizes.earningsBannerArtMaxFactor,
      );
      final artHeight = artWidth / AppSizes.earningsBannerArtAspectRatio;
      return _build(context, artWidth, artHeight);
    },
  );

  Widget _build(BuildContext context, double artWidth, double artHeight) {
    final colors = context.colors;
    final text = context.text;
    final onBanner = colors.onInverseSurface;
    return Stack(
      children: [
        Padding(
          // The artwork rises this much above the card.
          padding: EdgeInsets.only(
            top: math.max(0, artHeight - AppSizes.earningsBannerHeight),
          ),
          child: Container(
            constraints: const BoxConstraints(
              minHeight: AppSizes.earningsBannerHeight,
            ),
            decoration: BoxDecoration(
              color: colors.inverseSurface,
              borderRadius: AppRadius.tripCard,
            ),
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.mlg,
              end: artWidth,
              top: AppSpacing.smd,
              bottom: AppSpacing.smd,
            ),
            alignment: AlignmentDirectional.centerStart,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Pulsing dots in place of the amount while it loads, not a
                // skeleton over the card: a bare "\$0" read as real.
                if (loading)
                  LoadingDots(
                    key: EarningsWidgetKeys.totalEarningsLoading,
                    semanticLabel: context.l10n.kPleaseWait,
                    style: text.headlineSmall?.copyWith(color: onBanner),
                  )
                else
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: CountUpText(
                      total,
                      key: EarningsWidgetKeys.totalEarningsText,
                      format: format,
                      style: text.headlineSmall?.copyWith(color: onBanner),
                    ),
                  ),
                Text(
                  context.l10n.kWeeklyEarnings,
                  style: text.bodyMedium?.copyWith(color: onBanner),
                ),
                if (summary case final summary?) ...[
                  AppSpacing.vGapXs,
                  summary,
                ],
              ],
            ),
          ),
        ),
        PositionedDirectional(
          end: 0,
          bottom: 0,
          width: artWidth,
          height: artHeight,
          child: UniversalImage(
            path: Assets.images.earningsBanner.path,
            fit: BoxFit.contain,
          ),
        ),
      ],
    );
  }
}
