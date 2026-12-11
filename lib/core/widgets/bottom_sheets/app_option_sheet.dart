import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';

/// One row of an [AppOptionSheet].
@immutable
class AppOption<T> {
  const AppOption({required this.value, required this.label, this.key});

  final T value;
  final String label;

  /// Widget key of the row (Appium), from the screen's keys.
  final Key? key;
}

/// Modal sheet with a title and a short list of options; the selected one
/// is bold. A long list scrolls under the handle and title. Returns the
/// tapped value, or null when dismissed.
class AppOptionSheet<T> extends StatelessWidget {
  const AppOptionSheet({
    required this.title,
    required this.options,
    this.selected,
    super.key,
  });

  final String title;
  final List<AppOption<T>> options;
  final T? selected;

  static Future<T?> show<T>(
    BuildContext context, {
    required String title,
    required List<AppOption<T>> options,
    T? selected,
  }) => showModalBottomSheet<T>(
    context: context,
    useSafeArea: true,
    builder: (_) => AppOptionSheet<T>(
      key: CommonWidgetKeys.optionSheet,
      title: title,
      options: options,
      selected: selected,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = context.text;
    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // The modal sheet theme draws the (small) drag handle above.
          Text(
            title,
            key: CommonWidgetKeys.optionSheetTitle,
            style: text.titleMedium,
          ).withPadding(AppSpacing.screen),
          AppSpacing.vGapSm,
          // Scrolls when the options outgrow the sheet (e.g. payout weeks).
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final option in options)
                    PressableContainer(
                      key: option.key,
                      onTap: () => Navigator.of(context).pop(option.value),
                      child: Text(
                        option.label,
                        style: text.bodyLarge?.copyWith(
                          fontWeight: option.value == selected
                              ? AppFonts.semiBold
                              : null,
                        ),
                      ).withPadding(AppSpacing.screen.add(AppSpacing.vMd)),
                    ),
                  AppSpacing.vGapLg,
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
