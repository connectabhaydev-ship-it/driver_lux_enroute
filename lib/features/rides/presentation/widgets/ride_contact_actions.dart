import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/extensions/extensions.dart';
import '../../../../core/utils/url_launcher_utils.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../../../chat/presentation/args/chat_args.dart';
import '../../../chat/presentation/screens/chat_screen.dart';
import '../../domain/entities/ride_rider.dart';

/// Chat and call buttons for the rider (Active Ride, Ride Details), each
/// shown only when the rider has an id / a mobile. Only for rides that show
/// the rider's details.
List<Widget> rideContactActions(
  BuildContext context,
  RideRider rider, {
  required Key chatKey,
  required Key callKey,
}) {
  final l10n = context.l10n;
  return [
    if (rider.id case final riderId?)
      AppCircleButton(
        key: chatKey,
        icon: UniversalImage(path: Assets.svgs.message.path),
        semanticLabel: l10n.kChatWithRider,
        onTap: () => context.push(
          ChatScreen.routeName,
          extra: ChatArgs(
            peerId: riderId,
            name: rider.firstName,
            imageUrl: rider.profilePicUrl,
          ),
        ),
      ),
    if (rider.mobile case final mobile? when mobile.isNotEmpty)
      AppCircleButton(
        key: callKey,
        icon: UniversalImage(path: Assets.svgs.call.path),
        semanticLabel: l10n.kCallRider,
        onTap: () => _call(context, mobile),
      ),
  ];
}

Future<void> _call(BuildContext context, String mobile) async {
  final message = context.l10n.kCouldNotCall;
  if (!await UrlLauncherUtils.open('tel:$mobile')) {
    alertService.showErrorMessage(message);
  }
}
