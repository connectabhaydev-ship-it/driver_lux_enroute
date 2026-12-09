import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// "No Conversations Yet!" — chat icon in a soft circle above the title.
/// Shared by the conversations list and an empty chat thread.
class ChatEmptyState extends StatelessWidget {
  const ChatEmptyState({super.key});

  @override
  Widget build(BuildContext context) => AppEmptyState(
    imageSize: AppSizes.softCircle,
    imageGap: AppSpacing.lg,
    image: AppSoftCircle(
      child: UniversalImage(
        path: Assets.svgs.emptyChat.path,
        width: AppSizes.emptyChatIcon,
        height: AppSizes.emptyChatIcon,
      ),
    ),
    title: context.l10n.kNoConversationsYet,
  );
}
