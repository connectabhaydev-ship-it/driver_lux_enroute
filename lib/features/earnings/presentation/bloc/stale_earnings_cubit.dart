import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Whether the cached earnings miss a ride that ended since they were loaded.
/// They then reload silently the next time the tab shows. Held by the
/// dashboard and cached, so a ride that ends before Earnings opens counts too.
/// Starts due: earnings never loaded on this device are fetched anyway.
class StaleEarningsCubit extends HydratedCubit<bool> {
  StaleEarningsCubit() : super(true);

  /// A ride left the Upcoming list: its payout may be new.
  void rideEnded() => emit(true);

  /// The earnings were reloaded.
  void reloaded() => emit(false);

  @override
  bool? fromJson(Map<String, dynamic> json) => switch (json['stale']) {
    final bool stale => stale,
    _ => null,
  };

  @override
  Map<String, dynamic>? toJson(bool state) => {'stale': state};
}
