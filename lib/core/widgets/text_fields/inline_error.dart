import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// The error under a required item that is not a text field (photo, image
/// card, checkbox), shown like a field's validator error once the form was
/// submitted. Hidden while [visible] returns false.
class InlineError extends StatelessWidget {
  const InlineError({
    required this.listenable,
    required this.visible,
    required this.message,
    required this.textKey,
    this.center = false,
    this.padding = AppSpacing.vXs,
    super.key,
  });

  /// On the error text, so it is found only while the error shows.
  final Key textKey;

  /// Rechecks [visible] on every change.
  final Listenable listenable;
  final bool Function() visible;
  final String message;
  final bool center;

  /// Space around the text while it shows.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: listenable,
    builder: (context, _) => visible()
        ? Padding(
            padding: padding,
            child: Text(
              message,
              key: textKey,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}
