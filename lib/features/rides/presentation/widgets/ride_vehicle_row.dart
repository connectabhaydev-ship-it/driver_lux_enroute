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
    this.compact = false,
    this.fareBelowName = false,
    super.key,
  });

  final String name;
  final String? imageUrl;
  final num? fare;
  final String currencyCode;
  final int minutes;
  final num miles;

  /// Smaller name and fare, and no empty image box (ride offer dialog).
  final bool compact;

  /// The fare sits under the name instead of at the end (Ride Details and
  /// Ride Request overview card).
  final bool fareBelowName;

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    final muted = context.colors.onSurfaceVariant;
    final imageUrl = this.imageUrl;
    final fare = this.fare;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final titleStyle = compact || fareBelowName
        ? text.titleMedium
        : text.headlineSmall;
    return LayoutBuilder(
      builder: (context, constraints) {
        // Narrow screens: the image shrinks (same ratio) and the fare scales
        // down, each to a share of the row, so the name keeps the most room.
        final sideMax = constraints.maxWidth * AppSizes.vehicleRowSideFactor;
        final thumbWidth = math.min(AppSizes.vehicleThumbWidth, sideMax);
        return Row(
          children: [
            if (hasImage || !compact) ...[
              AppIconBox(
                size: thumbWidth,
                height:
                    thumbWidth *
                    AppSizes.vehicleThumbHeight /
                    AppSizes.vehicleThumbWidth,
                elevated: false,
                child: VehicleImage(imageUrl),
              ),
              AppSpacing.hGapMd,
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WordFitText(
                    name,
                    style: titleStyle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (fareBelowName && fare != null) ...[
                    AppSpacing.vGapXxs,
                    Text(
                      CurrencyUtils.format(fare, currencyCode: currencyCode),
                      style: text.titleSmall?.copyWith(
                        fontWeight: AppFonts.semiBold,
                      ),
                    ),
                  ],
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
            if (fare != null && !fareBelowName) ...[
              AppSpacing.hGapSm,
              // Natural width up to its share; shrinks to fit, never cuts.
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: sideMax),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerEnd,
                  child: Text(
                    CurrencyUtils.format(fare, currencyCode: currencyCode),
                    style: titleStyle,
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
