import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/env/environment_config.dart';
import '../../../generated/assets.gen.dart';
import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../validators/app_validators.dart';
import '../../widget_keys/widget_keys.dart';
import '../bottom_sheets/country_picker_sheet.dart';
import '../pressable_container.dart';
import '../universal_image.dart';
import 'custom_form_field.dart';

/// Phone number field with a country code prefix (flag · dial code ⌄).
///
/// The screen owns [country] (default [CountryPhones.defaultCountry]) and
/// sends `country.value.fullNumber(controller.text)` to the API. Tapping
/// the prefix opens [CountryPickerSheet]; production is locked to the
/// default country ([EnvironmentConfig.canChangePhoneCountry]). Digits only,
/// capped at the country's longest mobile length, validated with
/// [AppValidators.mobileFor] unless [validator] is given.
class PhoneField extends StatelessWidget {
  const PhoneField({
    required this.country,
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
    this.countryPickerEnabled,
    super.key,
  });

  final ValueNotifier<CountryPhoneMetadata> country;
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

  /// Overrides the flavor default (off in production).
  final bool? countryPickerEnabled;

  Future<void> _pickCountry(BuildContext context) async {
    final picked = await CountryPickerSheet.show(
      context,
      selected: country.value,
    );
    if (picked != null) country.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    final canPick =
        enabled &&
        !readOnly &&
        (countryPickerEnabled ??
            EnvironmentConfig.instance.canChangePhoneCountry);
    return ValueListenableBuilder<CountryPhoneMetadata>(
      valueListenable: country,
      builder: (context, selected, _) => CustomFormField(
        controller: controller,
        focusNode: focusNode,
        nextFocusNode: nextFocusNode,
        hintText: hintText ?? context.l10n.kEnterYourPhone,
        prefix: _CountryCodePrefix(
          country: selected,
          onTap: canPick ? () => _pickCountry(context) : null,
        ),
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumberNational],
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(selected.maxNationalLength),
        ],
        validator: validator ?? AppValidators.mobileFor(selected),
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        enabled: enabled,
        readOnly: readOnly,
        suffix: suffix,
      ),
    );
  }
}

/// Leading "🇺🇸 +1 ⌄", padded like [FieldIcon.leading]. Without [onTap]
/// (production) it is display-only and the chevron is hidden.
class _CountryCodePrefix extends StatelessWidget {
  const _CountryCodePrefix({required this.country, this.onTap});

  final CountryPhoneMetadata country;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppTextStyles.input.copyWith(
      color: colors.onSurface,
      fontWeight: AppFonts.semiBold,
    );
    final content = Padding(
      padding: const EdgeInsetsDirectional.only(
        start: AppSpacing.inputHorizontal,
        end: AppSpacing.sm,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(country.flagEmoji, style: style),
          AppSpacing.hGapSm,
          Text(country.dialCode, style: style),
          if (onTap != null) ...[
            AppSpacing.hGapXs,
            SizedBox.square(
              dimension: AppSizes.chevronGlyph,
              child: UniversalImage(
                path: Assets.svgs.arrowDown.path,
                fit: BoxFit.scaleDown,
                color: colors.onSurface,
              ),
            ),
          ],
        ],
      ),
    );
    return PressableContainer(
      key: CommonWidgetKeys.phoneFieldCountryCodeButton,
      onTap: onTap,
      tooltip: onTap == null ? null : context.l10n.kSelectCountry,
      child: content,
    );
  }
}
