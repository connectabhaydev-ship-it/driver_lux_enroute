import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// The message field with the round send button (Chat design: a white pill
/// with a soft shadow). The field grows to
/// [AppConstants.chatComposerMaxLines] lines (Enter adds a new line); the
/// attach and send buttons stay pinned to the top. [onSend] gets the text;
/// the field is cleared.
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
    final attach = onAttach;
    // The pill and its outline are drawn here, not by the field, so the
    // buttons sit beside the text and stay pinned to the top while the field
    // grows (InputDecorator always centres its prefix/suffix).
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.composer,
          border: focusNode.hasFocus
              ? Border.all(color: colors.tertiary, width: AppSizes.focusOutline)
              : Border.all(color: colors.outlineVariant),
          boxShadow: AppElevation.shadows(AppElevation.level3, colors.shadow),
        ),
        child: child,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (attach != null)
            _ComposerSlot(
              child: PressableContainer(
                key: ChatWidgetKeys.attachButton,
                onTap: attach,
                tooltip: context.l10n.kSendPhoto,
                child: SizedBox.square(
                  dimension: AppSizes.composerAction,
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
          Expanded(
            child: CustomFormField(
              key: ChatWidgetKeys.messageField,
              controller: controller,
              focusNode: focusNode,
              hintText: context.l10n.kTypeMessage,
              bordered: false,
              // The buttons' own padding is the gap beside the text.
              contentPadding: AppSpacing.input.copyWith(
                left: attach == null ? null : AppSpacing.none,
                right: AppSpacing.none,
              ),
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: TextCapitalization.sentences,
              minLines: 1,
              maxLines: AppConstants.chatComposerMaxLines,
              maxLength: AppConstants.chatMessageMaxLength,
              showCounter: false,
            ),
          ),
          _ComposerSlot(child: _SendButton(onTap: _send)),
        ],
      ),
    );
  }
}

/// Holds a composer button at the top, centred on the first line's height,
/// so it stays put as the field grows.
class _ComposerSlot extends StatelessWidget {
  const _ComposerSlot({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.inputHeight,
      child: Center(child: child.withPadding(AppSpacing.hXs)),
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
        dimension: AppSizes.composerAction,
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
