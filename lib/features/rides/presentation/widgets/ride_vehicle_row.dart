import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Car image, vehicle name, "12 min - 4.6 Km" and fare (the customer's trip
/// vehicle row). [minutes] / [miles] are hidden while both are 0.
class RideVehicleRow extends StatelessWidget {
  const RideVehicleRow({
    required this.name,
    required this.currencyCode,
    this.imageUrl,
    this.fare,
    this.minutes = 0,
    this.miles = 0,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final num? fare;
  final String currencyCode;
  final int minutes;
  final num miles;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final muted = context.colors.onSurfaceVariant;
    final imageUrl = this.imageUrl;
    final fare = this.fare;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Narrow screens: the image shrinks (same ratio) and the fare scales
        // down, each to a share of the row, so the name keeps the most room.
        final sideMax = constraints.maxWidth * AppSizes.vehicleRowSideFactor;
        final thumbWidth = math.min(AppSizes.vehicleThumbWidth, sideMax);
        return Row(
          children: [
            AppIconBox(
              size: thumbWidth,
              height:
                  thumbWidth *
                  AppSizes.vehicleThumbHeight /
                  AppSizes.vehicleThumbWidth,
              elevated: false,
              // TODO(icon): vehicle placeholder image when the ride has none.
              child: imageUrl == null || imageUrl.isEmpty
                  ? const SizedBox.shrink()
                  : UniversalImage.network(imageUrl, fit: BoxFit.contain),
            ),
            AppSpacing.hGapMd,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: text.headlineSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (minutes > 0 || miles > 0) ...[
                    AppSpacing.vGapXxs,
                    Row(
                      children: [
                        UniversalImage(
                          path: Assets.svgs.clock.path,
                          width: AppSizes.iconXs,
                          height: AppSizes.iconXs,
                          color: muted,
                        ),
                        AppSpacing.hGapXs,
                        Flexible(
                          child: Text(
                            context.l10n.kTripDurationDistance(
                              minutes,
                              NumberFormat(AppConstants.distancePattern)
                                  .format(miles * AppConstants.kmPerMile),
                            ),
                            style: text.bodyMedium?.copyWith(color: muted),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (fare != null) ...[
              AppSpacing.hGapSm,
              // Natural width up to its share; shrinks to fit, never cuts.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: sideMax),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    CurrencyUtils.format(fare, currencyCode: currencyCode),
                    style: text.headlineSmall,
                    maxLines: 1,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
