import '../localization/l10n/app_localizations.dart';

/// Part of the day, for the Home greeting. UI text: [GreetingPeriodX].
enum GreetingPeriod {
  morning,
  afternoon,
  evening;

  /// Morning before 12:00, afternoon before 17:00, evening otherwise.
  static GreetingPeriod of(DateTime time) => switch (time.hour) {
    < 12 => morning,
    < 17 => afternoon,
    _ => evening,
  };
}

/// UI text for [GreetingPeriod].
extension GreetingPeriodX on GreetingPeriod {
  /// "Good Morning", "Good Afternoon", "Good Evening".
  String greeting(AppLocalizations l10n) => switch (this) {
    GreetingPeriod.morning => l10n.kGoodMorning,
    GreetingPeriod.afternoon => l10n.kGoodAfternoon,
    GreetingPeriod.evening => l10n.kGoodEvening,
  };
}
