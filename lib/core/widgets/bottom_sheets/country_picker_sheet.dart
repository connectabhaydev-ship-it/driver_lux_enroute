import 'package:material_ui/material_ui.dart';

import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import '../text_fields/custom_form_field.dart';

/// Searchable list of [CountryPhones.all]. Returns the tapped country, or
/// null when dismissed.
class CountryPickerSheet extends StatefulWidget {
  const CountryPickerSheet({required this.selected, super.key});

  final CountryPhoneMetadata selected;

  static Future<CountryPhoneMetadata?> show(
    BuildContext context, {
    required CountryPhoneMetadata selected,
  }) => showModalBottomSheet<CountryPhoneMetadata>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => CountryPickerSheet(selected: selected),
  );

  @override
  State<CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<CountryPickerSheet> {
  final _search = TextEditingController();
  final _countries = ValueNotifier<List<CountryPhoneMetadata>>(
    CountryPhones.all,
  );

  @override
  void dispose() {
    _search.dispose();
    _countries.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    // Keeps the search field above the keyboard.
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      key: CommonWidgetKeys.countryPickerSheet,
      children: [
        // The modal sheet theme already draws the drag handle.
        Text(context.l10n.kSelectCountry, style: context.text.titleMedium),
        AppSpacing.vGapMd,
        CustomFormField(
          key: CommonWidgetKeys.countryPickerSearchField,
          controller: _search,
          hintText: context.l10n.kSearchCountry,
          textInputAction: TextInputAction.search,
          onChanged: (query) => _countries.value = CountryPhones.search(query),
        ).withPadding(AppSpacing.screen),
        AppSpacing.vGapSm,
        Expanded(
          child: ValueListenableBuilder<List<CountryPhoneMetadata>>(
            valueListenable: _countries,
            builder: (context, countries, _) => ListView.builder(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: countries.length,
              itemBuilder: (context, i) => _CountryRow(
                country: countries[i],
                selected: countries[i] == widget.selected,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({required this.country, required this.selected});

  final CountryPhoneMetadata country;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = context.text.bodyLarge?.copyWith(
      fontWeight: selected ? AppFonts.semiBold : null,
    );
    return PressableContainer(
      key: CommonWidgetKeys.countryPickerItem(country.isoCode),
      onTap: () => Navigator.of(context).pop(country),
      child: Padding(
        padding: AppSpacing.screen.add(AppSpacing.vSmd),
        child: Row(
          children: [
            Text(country.flagEmoji, style: style),
            AppSpacing.hGapSmd,
            Expanded(child: Text(country.name, style: style)),
            AppSpacing.hGapSm,
            Text(
              country.dialCode,
              style: style?.copyWith(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
