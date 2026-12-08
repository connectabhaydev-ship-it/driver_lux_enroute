import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// Screen title with an optional gray subtitle (design: "Welcome back" /
/// "Sign in to plan your next ride", "Verify your email" …).
///
/// Subtitle: Body (14 / 400), line height 100%, letter spacing 0.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(title, style: context.text.headlineSmall),
      if (subtitle != null) ...[
        AppSpacing.vGapXs,
        Text(
          subtitle!,
          style: context.text.bodyMedium?.copyWith(
            height: AppTextStyles.solidLineHeight,
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ],
  );
}
