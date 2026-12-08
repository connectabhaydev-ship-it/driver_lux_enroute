import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// Centered gray text, optionally between two lines
/// (design: "OR" without lines, "or continue with" with lines).
class AppDividerText extends StatelessWidget {
  const AppDividerText({required this.text, this.showLines = true, super.key});

  final String text;
  final bool showLines;

  @override
  Widget build(BuildContext context) {
    final label = Padding(
      padding: AppSpacing.hMd,
      child: Text(
        text,
        style: context.text.bodyMedium?.copyWith(
          color: context.colors.onSurfaceVariant,
        ),
      ),
    );
    if (!showLines) return Center(child: label);
    return Row(
      children: [
        const Expanded(child: Divider()),
        label,
        const Expanded(child: Divider()),
      ],
    );
  }
}
