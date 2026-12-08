import 'package:material_ui/material_ui.dart';

import '../../tokens/app_radius.dart';
import '../../tokens/app_text_styles.dart';

/// Calendar look (design: "Select Date" — selected day is a black rounded
/// square with white text). Applies to Flutter's `CalendarDatePicker` and
/// `showDatePicker`, so no calendar package is needed.
@immutable
abstract final class CustomDatePickerTheme {
  const CustomDatePickerTheme._();

  static DatePickerThemeData light(ColorScheme colors) => DatePickerThemeData(
    backgroundColor: colors.surface,
    surfaceTintColor: Colors.transparent,
    headerForegroundColor: colors.onSurface,
    weekdayStyle: AppTextStyles.body.copyWith(color: colors.onSurfaceVariant),
    dayStyle: AppTextStyles.body,
    dayShape: const WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: AppRadius.rSm),
    ),
    dayBackgroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected) ? colors.primary : null,
    ),
    dayForegroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.onPrimary
          : states.contains(WidgetState.disabled)
          ? colors.outline
          : colors.onSurface,
    ),
    todayForegroundColor: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.selected)
          ? colors.onPrimary
          : colors.tertiary,
    ),
    todayBorder: BorderSide.none,
    yearStyle: AppTextStyles.body,
  );
}
