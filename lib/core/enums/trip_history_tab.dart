import '../localization/l10n/app_localizations.dart';
import 'booking_sort_by.dart';
import 'booking_status.dart';
import 'booking_time_filter.dart';
import 'sort_order.dart';

/// The Upcoming / Completed / Cancelled tabs of History, and which bookings
/// each lists (`GET /api/booking?time=&status=`). UI text: [TripHistoryTabX].
enum TripHistoryTab {
  upcoming,
  completed,
  cancelled;

  /// `time`: upcoming = scheduled and active rides plus open offers. Null for the others: the
  /// server reads `time=past` as completed / cancelled / rescheduled and
  /// ignores `status`, so they filter by [status] alone.
  BookingTimeFilter? get time => switch (this) {
    TripHistoryTab.upcoming => BookingTimeFilter.future,
    TripHistoryTab.completed || TripHistoryTab.cancelled => null,
  };

  /// `status` filter; null lists every status of [time].
  BookingStatus? get status => switch (this) {
    TripHistoryTab.upcoming => null,
    TripHistoryTab.completed => BookingStatus.completed,
    TripHistoryTab.cancelled => BookingStatus.cancelled,
  };

  /// `sortBy`: Upcoming by pickup time. Completed and Cancelled send none:
  /// the server lists the most recently finished ride first (completion or
  /// cancellation time), which a `sortBy` would override.
  BookingSortBy? get sortBy => switch (this) {
    TripHistoryTab.upcoming => BookingSortBy.scheduledDate,
    TripHistoryTab.completed || TripHistoryTab.cancelled => null,
  };

  /// `sortOrder`: Upcoming soonest pickup first; the others the server's.
  SortOrder? get sortOrder => switch (this) {
    TripHistoryTab.upcoming => SortOrder.asc,
    TripHistoryTab.completed || TripHistoryTab.cancelled => null,
  };

  /// The tab named [name] (e.g. the `tab` query parameter), or null.
  static TripHistoryTab? tryParse(String? name) => values.asNameMap()[name];
}

/// UI text for [TripHistoryTab].
extension TripHistoryTabX on TripHistoryTab {
  /// "Upcoming", "Completed", "Cancelled".
  String label(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.upcoming => l10n.kUpcoming,
    TripHistoryTab.completed => l10n.kTripCompleted,
    TripHistoryTab.cancelled => l10n.kTripCancelled,
  };

  /// Empty-state title.
  String emptyTitle(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.upcoming => l10n.kNoUpcomingRides,
    TripHistoryTab.completed => l10n.kNoCompletedRides,
    TripHistoryTab.cancelled => l10n.kNoCancelledRides,
  };

  /// Empty-state message.
  String emptyMessage(AppLocalizations l10n) => switch (this) {
    TripHistoryTab.upcoming => l10n.kNoUpcomingRidesMessage,
    TripHistoryTab.completed => l10n.kNoCompletedRidesMessage,
    TripHistoryTab.cancelled => l10n.kNoCancelledRidesMessage,
  };
}
