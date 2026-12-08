import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../extensions/widget_extensions.dart';
import '../links/app_text_link.dart';

/// Text action at the end of a field (design: "Change" on a locked email /
/// phone field). Always the primary text colour (black), so every field
/// suffix looks the same, unless [color] is passed (Ride Summary "Edit" is
/// the yellow accent). Pass it as the field's `suffix`.
class FieldSuffixLink extends StatelessWidget {
  const FieldSuffixLink({
    required this.text,
    required this.onTap,
    this.color,
    super.key,
  });

  final String text;
  final VoidCallback? onTap;

  /// Defaults to the primary text colour (`onSurface`).
  final Color? color;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    child: AppTextLink(
      text: text,
      onTap: onTap,
      color: color ?? context.colors.onSurface,
    ),
  ).withPadding(AppSpacing.hMd);
}
