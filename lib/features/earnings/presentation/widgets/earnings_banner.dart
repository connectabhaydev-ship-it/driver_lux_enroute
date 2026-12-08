import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Black "Total Earnings" card with the money/car artwork on its
/// bottom-right, rising above the card (design: Earnings header).
class EarningsBanner extends StatelessWidget {
  const EarningsBanner({required this.total, this.loading = false, super.key});

  /// The formatted total, e.g. `$600`.
  final String total;

  /// Shows a skeleton over the amount while it loads.
  final bool loading;

  static const double _artWidth =
      AppSizes.earningsBannerArtHeight * AppSizes.earningsBannerArtAspectRatio;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.text;
    final onBanner = colors.onInverseSurface;
    return SizedBox(
      height: AppSizes.earningsBannerArtHeight,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            height: AppSizes.earningsBannerHeight,
            child: Container(
              decoration: BoxDecoration(
                color: colors.inverseSurface,
                borderRadius: AppRadius.tripCard,
              ),
              padding: const EdgeInsetsDirectional.only(
                start: AppSpacing.mlg,
                end: _artWidth,
              ),
              alignment: AlignmentDirectional.centerStart,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      total,
                      key: EarningsWidgetKeys.totalEarningsText,
                      maxLines: 1,
                      style: text.headlineSmall?.copyWith(color: onBanner),
                    ),
                  ).skeletonize(loading: loading),
                  Text(
                    context.l10n.kTotalEarnings,
                    style: text.bodyMedium?.copyWith(color: onBanner),
                  ),
                ],
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            width: _artWidth,
            height: AppSizes.earningsBannerArtHeight,
            child: UniversalImage(
              path: Assets.images.earningsBanner.path,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}
