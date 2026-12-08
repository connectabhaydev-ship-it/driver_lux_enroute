import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../pressable_container.dart';
import 'field_icon.dart';

/// A field you tap to choose a value (date / time, hours, any list): looks
/// like the text fields, shows [value] (or [hintText]) with a ⌄ on the right,
/// and calls [onTap] to open the picker. The screen / bloc holds the value.
///
/// ```dart
/// AppSelectField(
///   hintText: l10n.kSelectHours,
///   value: state.hours?.label,
///   onTap: () => _pickHours(context),
/// )
/// ```
/// Inside a [Form], [validator] receives [value].
class AppSelectField extends StatelessWidget {
  const AppSelectField({
    required this.onTap,
    this.value,
    this.hintText,
    this.prefixIcon,
    this.validator,
    this.autovalidateMode,
    this.enabled = true,
    this.contentPadding,
    super.key,
  });

  final VoidCallback? onTap;

  /// Text of the chosen value; null shows [hintText].
  final String? value;
  final String? hintText;

  /// Leading icon asset path.
  final String? prefixIcon;
  final FormFieldValidator<String>? validator;

  /// E.g. `always` once a form was submitted, so the error clears as soon
  /// as a value is picked.
  final AutovalidateMode? autovalidateMode;
  final bool enabled;

  /// Inner padding; `AppSpacing.inputLg` for a 72 dp field. Theme default
  /// when null.
  final EdgeInsetsGeometry? contentPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FormField<String>(
      // Re-validate against the current value, not a stale copy.
      validator: validator == null ? null : (_) => validator!(value),
      autovalidateMode: autovalidateMode,
      builder: (state) => Opacity(
        opacity: enabled ? 1 : AppOpacity.disabledContent,
        child: PressableContainer(
          onTap: enabled ? onTap : null,
          child: InputDecorator(
            isEmpty: value == null,
            decoration: InputDecoration(
              hintText: hintText,
              errorText: state.errorText,
              enabled: enabled,
              contentPadding: contentPadding,
              prefixIcon: prefixIcon == null
                  ? null
                  : FieldIcon.leading(prefixIcon!),
              suffixIcon: FieldIcon.trailing(Assets.svgs.arrowDown.path),
            ),
            child: Text(
              value ?? '',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.input.copyWith(color: colors.onSurface),
            ),
          ),
        ),
      ),
    );
  }
}
