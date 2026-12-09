import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/ride_rider.dart';

/// The rider as a card tile: photo, name and (when [showMobile]) mobile.
/// A request hides the mobile until the driver accepts.
class RideRiderTile extends StatelessWidget {
  const RideRiderTile({required this.rider, this.showMobile = true, super.key});

  final RideRider rider;
  final bool showMobile;

  @override
  Widget build(BuildContext context) => AppTile(
    shape: AppTileShape.card,
    leadingSize: AppSizes.avatarLg,
    leading: AppAvatar(imageUrl: rider.profilePicUrl, size: AppSizes.avatarLg),
    title: rider.firstName ?? AppStrings.emptyValue,
    subtitle: showMobile ? rider.mobile : null,
    // TODO(rides): call / chat with the rider once designed.
  );
}
