import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// A solid yellow unread count (inbox rows, the Settings "Messages" row);
/// nothing when [count] is 0.
class ChatUnreadBadge extends StatelessWidget {
  const ChatUnreadBadge({required this.count, super.key});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Semantics(
      label: context.l10n.kUnreadCount(count),
      excludeSemantics: true,
      child: AppToneBadge(label: '$count', tone: AppTone.warning, filled: true),
    );
  }
}
