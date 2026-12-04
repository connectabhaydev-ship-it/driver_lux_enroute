import 'package:flutter/widgets.dart';

/// Languages the app ships. Add a value here together with its `app_<code>.arb`.
enum SupportedLanguage {
  english('en', 'English');

  const SupportedLanguage(this.code, this.nativeName);

  final String code;

  /// Name shown in a language picker, in the language itself.
  final String nativeName;

  Locale get locale => Locale(code);

  static SupportedLanguage fromCode(String? code) =>
      SupportedLanguage.values.firstWhere(
        (language) => language.code == code,
        orElse: () => SupportedLanguage.english,
      );
}

@immutable
abstract final class AppLocale {
  const AppLocale._();

  static const Locale fallbackLocale = Locale('en');

  static final List<Locale> supportedLocales = SupportedLanguage.values
      .map((language) => language.locale)
      .toList(growable: false);
}
