import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import 'field_icon.dart';
import 'outside_tap_unfocus.dart';

/// The app's text field (design: text fields): a filled pill field with an optional leading icon. Styling comes from the
/// theme's `inputDecorationTheme`; specialised fields ([EmailField],
/// `PasswordField`) are built on it.
///
/// The screen owns [controller] and [focusNode] and disposes them
/// (docs/project/rules.md → "Focus nodes and controllers"). Pass [nextFocusNode] to move
/// to the next field on submit; the keyboard action then defaults to "next",
/// otherwise "done".
class CustomFormField extends StatelessWidget {
  const CustomFormField({
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.hintText,
    this.hint,
    this.contentPadding,
    this.prefixIcon,
    this.prefix,
    this.suffixIcon,
    this.suffix,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.onTap,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.greyOutWhenLocked = true,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.showCounter = true,
    this.bordered = true,
    this.fillColor,
    this.borderRadius,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Focused when this field is submitted.
  final FocusNode? nextFocusNode;

  final String? hintText;

  /// A hint widget instead of [hintText] (e.g. `AnimatedHintField`'s cycler),
  /// drawn in the theme's hint style and hidden once there's text.
  final Widget? hint;

  /// Overrides the theme padding, for the chat composer's side padding only.
  /// Every field keeps the one 52 dp height ([AppSpacing.input]).
  final EdgeInsetsGeometry? contentPadding;

  /// Leading icon asset path (drawn by [FieldIcon]).
  final String? prefixIcon;

  /// Custom leading widget (e.g. the phone country code); wins over [prefixIcon].
  final Widget? prefix;

  /// Trailing icon, e.g. `FieldIcon.trailing(path, onTap: …)`.
  final FieldIcon? suffixIcon;

  /// Custom trailing widget (e.g. a "Change" text link); wins over
  /// [suffixIcon]. Use [readOnly] (not `enabled: false`) to keep it tappable
  /// on a locked field.
  final Widget? suffix;

  /// Overrides the theme's light-gray fill (e.g. the white chat composer).
  final Color? fillColor;

  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;

  /// Gives the field a grey fill while it is [readOnly] or not [enabled], so
  /// view-only data looks different from an editable field (text stays
  /// fully readable). Pass `false` for tap-through fields that open a picker
  /// or search (home "Where to?", booking pickup / drop-off).
  final bool greyOutWhenLocked;

  final int? maxLines;

  final int? minLines;

  /// Character limit, with a counter if [showCounter]. Null applies the default
  /// [AppConstants.fieldMaxLength] limit without a counter.
  final int? maxLength;

  /// False hides the counter of an explicit [maxLength] (the chat composer).
  final bool showCounter;

  /// False drops every border and the fill, for a field drawn inside a
  /// container that paints its own background and outline (the chat
  /// composer); otherwise the field's square fill covers that outline.
  final bool bordered;

  /// Corners of the border; null keeps the theme's pill
  /// ([AppRadius.input]). E.g. [AppRadius.inputMultiline] for a feedback box.
  final BorderRadius? borderRadius;

  bool get _hasCounter => maxLength != null && showCounter;

  /// Puts the counter [AppSpacing.xxs] from the field's end edge; an error
  /// keeps its place at the start. The decorator adds the outline's
  /// `gapPadding` to both sides, so it is taken off the end here.
  static EdgeInsetsDirectional _counterPadding(InputBorder? border) {
    final gap = border is OutlineInputBorder ? border.gapPadding : 0.0;
    return EdgeInsetsDirectional.only(
      start: AppSpacing.inputHorizontal,
      top: AppSpacing.xs,
      end: AppSpacing.xxs - gap,
    );
  }

  static Widget? _noCounter(
    BuildContext context, {
    required int currentLength,
    required bool isFocused,
    required int? maxLength,
  }) => null;

  /// Flutter scrolls the cursor line into view, not the field. This adds the
  /// rest of the field below that line plus [AppSpacing.keyboardGap], so the
  /// whole field clears the keyboard.
  EdgeInsets _scrollPadding(BuildContext context) {
    final lines = obscureText ? 1 : (minLines ?? maxLines ?? 1);
    final line = MediaQuery.textScalerOf(context).scale(AppSizes.inputTextLine);
    return EdgeInsets.fromLTRB(
      AppSpacing.mlg,
      AppSpacing.mlg,
      AppSpacing.mlg,
      AppSpacing.input.bottom + line * (lines - 1) + AppSpacing.keyboardGap,
    );
  }

  void _submitted(String value) {
    nextFocusNode?.requestFocus();
    onFieldSubmitted?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inputTheme = theme.inputDecorationTheme;
    final greyedOut = greyOutWhenLocked && (readOnly || !enabled);
    // [borderRadius] replaces the theme's pill corners when given.
    final radius = borderRadius;
    InputBorder? shaped(InputBorder? border) =>
        radius != null && border is OutlineInputBorder
        ? border.copyWith(borderRadius: radius)
        : border;

    return OutsideTapUnfocus(
      builder: (context, onTapOutside, onTapUpOutside) => TextFormField(
        controller: controller,
        focusNode: focusNode,
        validator: validator,
        onChanged: onChanged,
        onFieldSubmitted: _submitted,
        onTap: onTap,
        onTapOutside: onTapOutside,
        onTapUpOutside: onTapUpOutside,
        scrollPadding: _scrollPadding(context),
        keyboardType: keyboardType,
        textInputAction:
            textInputAction ??
            (nextFocusNode != null
                ? TextInputAction.next
                : TextInputAction.done),
        textCapitalization: textCapitalization,
        autofillHints: autofillHints,
        inputFormatters: inputFormatters,
        obscureText: obscureText,
        readOnly: readOnly,
        enabled: enabled,
        minLines: obscureText ? null : minLines,
        maxLines: obscureText ? 1 : maxLines,
        maxLength: maxLength ?? AppConstants.fieldMaxLength,
        buildCounter: _hasCounter ? null : _noCounter,
        style: AppTextStyles.input.copyWith(color: theme.colorScheme.onSurface),
        decoration: InputDecoration(
          hintText: hintText,
          filled: bordered ? null : false,
          fillColor: greyedOut
              ? theme.colorScheme.onSurface.withValues(
                  alpha: AppOpacity.disabledContainer,
                )
              : fillColor,
          contentPadding: contentPadding,
          supportingTextPadding: _hasCounter
              ? _counterPadding(inputTheme.border)
              : null,
          hint: hint == null
              ? null
              : DefaultTextStyle.merge(
                  style: theme.inputDecorationTheme.hintStyle,
                  child: hint!,
                ),
          prefixIcon:
              prefix ??
              (prefixIcon == null ? null : FieldIcon.leading(prefixIcon!)),
          prefixIconConstraints: const BoxConstraints(
            minHeight: AppSizes.minTouchTarget,
            maxHeight: AppSizes.minTouchTarget,
          ),
          suffixIcon: suffix ?? suffixIcon,
          // A read-only field never shows the focused border: it keeps its
          // resting (or error) border when tapped.
          border: bordered ? shaped(inputTheme.border) : InputBorder.none,
          enabledBorder: bordered
              ? shaped(inputTheme.enabledBorder)
              : InputBorder.none,
          disabledBorder: bordered
              ? shaped(inputTheme.disabledBorder)
              : InputBorder.none,
          errorBorder: bordered
              ? shaped(inputTheme.errorBorder)
              : InputBorder.none,
          focusedBorder: !bordered
              ? InputBorder.none
              : shaped(
                  readOnly
                      ? inputTheme.enabledBorder
                      : inputTheme.focusedBorder,
                ),
          focusedErrorBorder: !bordered
              ? InputBorder.none
              : shaped(
                  readOnly
                      ? inputTheme.errorBorder
                      : inputTheme.focusedErrorBorder,
                ),
        ),
        autovalidateMode: AutovalidateMode.onUserInteraction,
      ),
    );
  }
}
