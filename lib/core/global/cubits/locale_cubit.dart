import 'package:flutter/widgets.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../localization/app_locale.dart';
import '../states/locale_state.dart';

/// App-wide locale, persisted across launches.
/// Uses the **preferences** storage (survives logout), passed from DI.
class LocaleCubit extends HydratedCubit<LocaleState> {
  LocaleCubit({super.storage})
    : super(
        const LocaleState(
          currentLocale: AppLocale.fallbackLocale,
          selectedLocale: AppLocale.fallbackLocale,
        ),
      );

  /// Marks [locale] as picked without applying it (e.g. a picker with a Save button).
  void selectLocale(Locale locale) =>
      emit(state.copyWith(selectedLocale: locale));

  /// Applies the picked locale.
  void applySelectedLocale() =>
      emit(state.copyWith(currentLocale: state.selectedLocale));

  /// Picks and applies [locale] at once.
  void applyLocale(Locale locale) =>
      emit(LocaleState(currentLocale: locale, selectedLocale: locale));

  @override
  LocaleState? fromJson(Map<String, dynamic> json) {
    final current = SupportedLanguage.fromCode(json['currentLocale'] as String?)
        .locale;
    final selected = SupportedLanguage.fromCode(
      json['selectedLocale'] as String?,
    ).locale;
    return LocaleState(currentLocale: current, selectedLocale: selected);
  }

  @override
  Map<String, dynamic>? toJson(LocaleState state) => {
    'currentLocale': state.currentLocale.languageCode,
    'selectedLocale': state.selectedLocale.languageCode,
  };
}
