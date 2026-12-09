import '../localization/l10n/app_localizations.dart';
import 'booking_status.dart';
import 'booking_time_filter.dart';

/// The Ongoing / Completed / Cancelled tabs of History, and which bookings
/// each lists (`GET /api/booking?time=&status=`). UI text: [TripHistoryTabX].
enum TripHistoryTab {
  ongoing,
  completed,
  cancelled;

  /// `time`: ongoing = enRoute / arrived / onTrip. Null for the others: the
  /// server reads `time=past` as completed / cancelled / rescheduled and
  /// ignores `status`, so they filter by [status] alone.
  BookingTimeFilter? get time => switch (this) {
    TripHistoryTab.ongoing => BookingTimeFilter.present,
    TripHistoryTab.completed || TripHistoryTab.cancelled => null,
  };

  /// `status` filter; null lists every status of [time].
  BookingStatus? get status => switch (this) {
    TripHistoryTab.ongoing => null,
    TripHistoryTab.completed => BookingStatus.completed,
    TripHistoryTab.cancelled => BookingStatus.cancelled,
  };

  /// The tab named [name] (e.g. the `tab` query parameter), or null.
  static TripHistoryTab? tryParse(String? name) => values.asNameMap()[name];
}

/// UI text for [TripHistoryTab].
extension TripHistoryTabX on TripHistoryTab {
  /// "Ongoing", "Completed", "Cancelled".
  String label(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.ongoing => l10n.kOngoing,
    TripHistoryTab.completed => l10n.kTripCompleted,
    TripHistoryTab.cancelled => l10n.kTripCancelled,
  };

  /// Empty-state title.
  String emptyTitle(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.ongoing => l10n.kNoOngoingRides,
    TripHistoryTab.completed => l10n.kNoCompletedRides,
    TripHistoryTab.cancelled => l10n.kNoCancelledRides,
  };

  /// Empty-state message.
  String emptyMessage(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.ongoing => l10n.kNoOngoingRidesMessage,
    TripHistoryTab.completed => l10n.kNoCompletedRidesMessage,
    TripHistoryTab.cancelled => l10n.kNoCancelledRidesMessage,
  };
}
