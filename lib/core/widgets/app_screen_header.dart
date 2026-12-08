import 'package:material_ui/material_ui.dart';

import '../design_system/design_system.dart';
import '../extensions/context_extensions.dart';

/// Screen title with an optional gray subtitle (design: "Welcome back" /
/// "Sign in to plan your next ride", "Verify your email" …). The single
/// source of the title/subtitle styles: screens use this widget instead of
/// styling their own title and subtitle text.
///
/// Subtitle: Body (14 / 400), letter spacing 0, Poppins' own line height.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    required this.title,
    this.subtitle,
    this.textAlign = TextAlign.start,
    this.gap = AppSpacing.vGapXs,
    this.titleKey,
    this.subtitleKey,
    super.key,
  });

  final String title;
  final String? subtitle;

  /// [TextAlign.center] centres both lines (e.g. a success screen).
  final TextAlign textAlign;

  /// Space between the title and the subtitle.
  final Widget gap;

  final Key? titleKey;
  final Key? subtitleKey;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: textAlign == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(
        title,
        key: titleKey,
        textAlign: textAlign,
        style: context.text.headlineSmall,
      ),
      if (subtitle case final subtitle?) ...[
        gap,
        Text(
          subtitle,
          key: subtitleKey,
          textAlign: textAlign,
          // Poppins' own line height, not the design's 100%: at 100% a
          // subtitle that wraps has its lines touching.
          style: context.text.bodyMedium?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    ],
  );
}
