import '../localization/l10n/app_localizations.dart';

/// The Upcoming / Past switch of Trip History. UI text: [TripHistoryTabX].
enum TripHistoryTab {
  upcoming,
  past;

  /// The tab named [name] (e.g. the `tab` query parameter), or null.
  static TripHistoryTab? tryParse(String? name) => values.asNameMap()[name];
}

/// UI text for [TripHistoryTab].
extension TripHistoryTabX on TripHistoryTab {
  /// "Upcoming", "Past".
  String label(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.upcoming => l10n.kUpcoming,
    TripHistoryTab.past => l10n.kPast,
  };
}
