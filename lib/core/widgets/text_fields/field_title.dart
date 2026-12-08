import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// Title above a form field (design: "Email address" over the field).
/// A separate widget on purpose: fields never carry their own title, so a
/// screen decides where titles go. Includes the gap to the field below.
/// Style: Body (14 / 400), line height 100%, letter spacing 0.
///
/// ```dart
/// FieldTitle(l10n.kEmailAddress),
/// EmailField(controller: _email, focusNode: _emailFocus),
/// ```
class FieldTitle extends StatelessWidget {
  const FieldTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(
      text,
      style: context.text.bodyMedium?.copyWith(
        height: AppTextStyles.solidLineHeight,
        color: context.colors.onSurface,
      ),
    ),
  );
}
