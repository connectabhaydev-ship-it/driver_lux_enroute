part of 'ride_list_cubit.dart';

/// A paged ride list (Upcoming Rides, a History tab): the rides loaded so far (null until first loaded), the
/// total across all pages, the load status and the last error (toasted once).
@immutable
class RideListState extends Equatable {
  const RideListState({
    this.rides,
    this.totalCount = 0,
    this.apiStatus = ApiStatus.initial,
    this.loadingMore = false,
    this.errorMessage,
  });

  /// Null before the first load (no cache): the screen shows its skeleton.
  final List<Ride>? rides;

  /// `totalCount` of the last page loaded.
  final int totalCount;

  /// The first page (load / pull to refresh) status.
  final ApiStatus apiStatus;

  /// The next page is being fetched (a skeleton card ends the list).
  final bool loadingMore;

  /// Shown once as an error toast; cleared before each request.
  final String? errorMessage;

  /// Nothing to show yet: the list shows its skeleton.
  bool get isFirstLoad => rides == null;

  /// More rides remain on the server.
  bool get hasMore => (rides?.length ?? 0) < totalCount;

  /// The rides under way (on the way, arrived, on trip), soonest first.
  List<Ride> get underway => [
    for (final r in rides ?? const <Ride>[])
      if (r.isInProgress) r,
  ];

  /// A ride other than [rideId] is under way.
  bool hasOtherUnderway(String rideId) => underway.any((r) => r.id != rideId);

  /// [rides] with the open ride requests on top; each group keeps its order.
  /// For display only: [rides] stays in the server's order for paging.
  List<Ride> get requestsFirst {
    final all = rides ?? const <Ride>[];
    return [
      for (final r in all)
        if (r.isRequest) r,
      for (final r in all)
        if (!r.isRequest) r,
    ];
  }

  bool get isBusy => apiStatus.isLoading || loadingMore;

  RideListState copyWith({
    List<Ride>? rides,
    int? totalCount,
    ApiStatus? apiStatus,
    bool? loadingMore,
    String? errorMessage,
    bool clearError = false,
  }) => RideListState(
    rides: rides ?? this.rides,
    totalCount: totalCount ?? this.totalCount,
    apiStatus: apiStatus ?? this.apiStatus,
    loadingMore: loadingMore ?? this.loadingMore,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    rides,
    totalCount,
    apiStatus,
    loadingMore,
    errorMessage,
  ];
}
