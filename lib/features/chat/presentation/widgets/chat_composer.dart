import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// The message field with the round send button (Chat design: a white pill
/// with a soft shadow). [onSend] gets the text; the field is cleared.
class ChatComposer extends StatelessWidget {
  const ChatComposer({
    required this.controller,
    required this.focusNode,
    required this.onSend,
    this.onAttach,
    super.key,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onSend;

  /// Picks a photo to send; no attach button when null.
  final VoidCallback? onAttach;

  void _send() {
    final text = controller.text;
    if (text.trim().isEmpty) return;
    onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadius.input,
        boxShadow: AppElevation.shadows(AppElevation.level3, colors.shadow),
      ),
      child: CustomFormField(
        key: ChatWidgetKeys.messageField,
        controller: controller,
        focusNode: focusNode,
        hintText: context.l10n.kTypeMessage,
        fillColor: colors.surface,
        textInputAction: TextInputAction.send,
        textCapitalization: TextCapitalization.sentences,
        onFieldSubmitted: (_) => _send(),
        prefix: switch (onAttach) {
          final attach? => Padding(
            padding: AppSpacing.allXs,
            child: PressableContainer(
              key: ChatWidgetKeys.attachButton,
              onTap: attach,
              tooltip: context.l10n.kSendPhoto,
              child: SizedBox.square(
                dimension: AppSizes.buttonHeight,
                child: Center(
                  child: UniversalImage(
                    path: Assets.svgs.gallery.path,
                    width: AppSizes.iconSm,
                    height: AppSizes.iconSm,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ),
          ),
          null => null,
        },
        suffix: Padding(
          padding: AppSpacing.allXs,
          child: _SendButton(onTap: _send),
        ),
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return PressableContainer(
      key: ChatWidgetKeys.sendButton,
      onTap: onTap,
      tooltip: context.l10n.kSendMessage,
      child: SizedBox.square(
        dimension: AppSizes.buttonHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: UniversalImage(
              path: Assets.svgs.send.path,
              width: AppSizes.iconSm,
              height: AppSizes.iconSm,
              color: colors.onPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
