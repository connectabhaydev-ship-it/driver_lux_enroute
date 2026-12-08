import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import 'custom_form_field.dart';

/// Email field: email icon, email keyboard and
/// autofill, validated with [AppValidators.email] unless [validator] is given.
class EmailField extends StatelessWidget {
  const EmailField({
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.hintText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
    this.readOnly = false,
    this.suffix,
    super.key,
  });

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocusNode;

  final String? hintText;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;

  /// Locked but still focusable, so a [suffix] stays tappable.
  final bool readOnly;

  /// Trailing widget, e.g. a "Change" link.
  final Widget? suffix;

  @override
  Widget build(BuildContext context) => CustomFormField(
    controller: controller,
    focusNode: focusNode,
    nextFocusNode: nextFocusNode,
    hintText: hintText ?? context.l10n.kEnterYourEmail,
    prefixIcon: Assets.svgs.email.path,
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.email],
    validator: validator ?? AppValidators.email,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    enabled: enabled,
    readOnly: readOnly,
    suffix: suffix,
  );
}
