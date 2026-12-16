import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import '../../widget_keys/widget_keys.dart';
import '../text_fields/outside_tap_unfocus.dart';

/// One-time-code input (design: OTP boxes): [length] rounded boxes, the
/// active one outlined in the accent colour with a cursor, empty ones show
/// a dash. Built on one hidden [TextField], so keyboard, paste, backspace and
/// SMS autofill (`AutofillHints.oneTimeCode`) all work natively — no package.
///
/// The screen owns [controller] / [focusNode] and disposes them. Inside a
/// [Form] it validates with [AppValidators.otp] unless [validator] is given.
/// Appium types the whole code into `CommonWidgetKeys.otpInput`.
class OtpField extends StatelessWidget {
  const OtpField({
    required this.controller,
    required this.focusNode,
    this.length = AppConstants.otpLength,
    this.onCompleted,
    this.onChanged,
    this.validator,
    this.autofocus = true,
    this.enabled = true,
    super.key,
  });

  final TextEditingController controller;

  /// Required: the active-box highlight follows this node's focus.
  final FocusNode focusNode;
  final int length;

  /// Called once all [length] digits are entered.
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;
  final bool autofocus;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      initialValue: controller.text,
      enabled: enabled,
      // Validate the controller's text, not FormField's copy: the screen may
      // clear or set the controller (wrong code, resend) without a change event.
      validator: (_) =>
          (validator ?? (v) => AppValidators.otp(v, length: length))(
            controller.text,
          ),
      builder: (state) {
        final input = OutsideTapUnfocus(
          builder: (context, onTapOutside, onTapUpOutside) => TextField(
            key: CommonWidgetKeys.otpInput,
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            enabled: enabled,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(length),
            ],
            enableSuggestions: false,
            autocorrect: false,
            showCursor: false,
            // Digits are drawn by the boxes; the real field stays invisible.
            style: const TextStyle(color: Colors.transparent),
            decoration: const InputDecoration(
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              counterText: '',
              contentPadding: EdgeInsets.zero,
            ),
            onTapOutside: onTapOutside,
            onTapUpOutside: onTapUpOutside,
            // The boxes clear the keyboard, not just the hidden cursor line.
            scrollPadding: const EdgeInsets.only(
              top: AppSpacing.mlg,
              bottom: AppSizes.otpBoxHeight + AppSpacing.keyboardGap,
            ),
            // Keep the caret at the end so a tap never inserts mid-code.
            onTap: () => controller.selection = TextSelection.collapsed(
              offset: controller.text.length,
            ),
            onChanged: (value) {
              state.didChange(value);
              onChanged?.call(value);
              if (value.length == length) onCompleted?.call(value);
            },
          ),
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: context.l10n.kVerificationCode,
              child: SizedBox(
                height: AppSizes.otpBoxHeight,
                child: Stack(
                  children: [
                    ExcludeSemantics(
                      child: _Boxes(
                        controller: controller,
                        focusNode: focusNode,
                        length: length,
                        hasError: state.hasError,
                      ),
                    ),
                    Positioned.fill(child: input),
                  ],
                ),
              ),
            ),
            if (state.hasError) ...[
              AppSpacing.vGapSm,
              Text(
                state.errorText!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body.copyWith(color: context.colors.error),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// The visible boxes; rebuilds only when the text or focus changes.
class _Boxes extends StatelessWidget {
  const _Boxes({
    required this.controller,
    required this.focusNode,
    required this.length,
    required this.hasError,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final int length;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListenableBuilder(
      listenable: Listenable.merge([controller, focusNode]),
      builder: (context, _) {
        final code = controller.text;
        final focused = focusNode.hasFocus;
        final active = code.length < length ? code.length : length - 1;
        return Row(
          children: [
            for (var i = 0; i < length; i++) ...[
              if (i > 0) AppSpacing.hGapSm,
              Expanded(
                child: _Box(
                  digit: i < code.length ? code[i] : null,
                  isActive: focused && i == active,
                  hasError: hasError,
                  colors: colors,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({
    required this.digit,
    required this.isActive,
    required this.hasError,
    required this.colors,
  });

  final String? digit;
  final bool isActive;
  final bool hasError;
  final ColorScheme colors;

  @override
  Widget build(BuildContext context) {
    final borderColor = hasError
        ? colors.error
        : isActive
        ? colors.tertiary
        : colors.outlineVariant;
    final Widget content;
    if (digit != null) {
      content = Text(
        digit!,
        style: AppTextStyles.heading2.copyWith(color: colors.onSurface),
      );
    } else if (isActive) {
      content = Container(
        width: AppSizes.focusOutline,
        height: AppSizes.otpCursorHeight,
        color: colors.tertiary,
      );
    } else {
      content = Text(
        AppStrings.otpPlaceholder,
        style: AppTextStyles.heading2.copyWith(color: colors.onSurfaceVariant),
      );
    }
    return AnimatedContainer(
      duration: AppMotion.fast,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: AppRadius.otpBox,
        border: Border.all(
          color: borderColor,
          width: isActive || hasError
              ? AppSizes.focusOutline
              : AppSizes.borderThin,
        ),
      ),
      child: content,
    );
  }
}
