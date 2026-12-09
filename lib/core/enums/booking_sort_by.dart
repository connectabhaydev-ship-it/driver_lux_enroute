/// What `GET /api/booking` sorts by (`sortBy`). Not sent → the server's
/// default order.
enum BookingSortBy {
  /// When the booking was last changed (`updatedAt`).
  updatedDate,

  /// When the booking was made.
  createdDate,

  /// The ride's scheduled time.
  scheduledDate;

  /// The API value (`sortBy` query parameter).
  String get apiKey => name;
}
