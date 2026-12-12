import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../domain/entities/ride_rider.dart';

/// The rider on Active Ride and Rate Rider: photo, name and average rating,
/// with [actions] (call / chat) at the end.
class RideRiderHeader extends StatelessWidget {
  const RideRiderHeader({
    required this.rider,
    this.actions = const [],
    super.key,
  });

  final RideRider rider;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final rating = rider.avgRating;
    return Row(
      children: [
        AppAvatar(imageUrl: rider.profilePicUrl, size: AppSizes.avatarRider),
        AppSpacing.hGapXs,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rider.firstName ?? AppStrings.emptyValue,
                style: context.text.labelLarge?.copyWith(
                  fontWeight: AppFonts.semiBold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (rating != null && rating > 0) ...[
                AppSpacing.vGapXs,
                AppToneBadge(
                  label: rating.toStringAsFixed(1),
                  tone: AppTone.inverse,
                  filled: true,
                  leading: UniversalImage(
                    path: Assets.svgs.star.path,
                    width: AppSizes.iconXxs,
                    height: AppSizes.iconXxs,
                    color: AppTone.inverse.onColor(context.colors),
                  ),
                ),
              ],
            ],
          ),
        ),
        for (final action in actions) ...[AppSpacing.hGapSm, action],
      ],
    );
  }
}
