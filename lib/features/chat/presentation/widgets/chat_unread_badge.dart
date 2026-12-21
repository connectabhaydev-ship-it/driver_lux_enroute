import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widgets/widgets.dart';

/// A solid yellow unread count (inbox rows, the Settings "Messages" row);
/// nothing when [count] is 0. [compact]: a small round badge for an icon
/// button's corner (chat button).
class ChatUnreadBadge extends StatelessWidget {
  const ChatUnreadBadge({required this.count, this.compact = false, super.key});

  final int count;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    return Semantics(
      label: context.l10n.kUnreadCount(count),
      excludeSemantics: true,
      child: compact
          ? _CompactBadge(label: '$count')
          : AppToneBadge(label: '$count', tone: AppTone.warning, filled: true),
    );
  }
}

/// [AppSizes.countBadge] circle (a pill past one digit) in the warning tone.
class _CompactBadge extends StatelessWidget {
  const _CompactBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSizes.countBadge,
        minHeight: AppSizes.countBadge,
      ),
      padding: AppSpacing.hXs,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppTone.warning.color(colors),
        borderRadius: AppRadius.rFull,
      ),
      child: Text(
        label,
        style: context.text.labelSmall?.copyWith(
          color: AppTone.warning.onColor(colors),
          height: 1,
        ),
      ),
    );
  }
}
