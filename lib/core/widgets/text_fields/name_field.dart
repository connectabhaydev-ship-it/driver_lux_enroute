import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import 'custom_form_field.dart';

/// Full-name field: person icon, word capitalisation and name autofill,
/// validated with [AppValidators.name] unless [validator] is given.
class NameField extends StatelessWidget {
  const NameField({
    this.controller,
    this.focusNode,
    this.nextFocusNode,
    this.hintText,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.enabled = true,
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

  @override
  Widget build(BuildContext context) => CustomFormField(
    controller: controller,
    focusNode: focusNode,
    nextFocusNode: nextFocusNode,
    hintText: hintText ?? context.l10n.kEnterFullName,
    prefixIcon: Assets.svgs.person.path,
    keyboardType: TextInputType.name,
    textCapitalization: TextCapitalization.words,
    autofillHints: const [AutofillHints.name],
    validator: validator ?? AppValidators.name,
    onChanged: onChanged,
    onFieldSubmitted: onFieldSubmitted,
    enabled: enabled,
  );
}
