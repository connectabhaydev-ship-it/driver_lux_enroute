import 'package:hydrated_bloc/hydrated_bloc.dart';

import '../../../../core/enums/enums.dart';

/// The History tabs whose cached list misses a ride that ended since it was
/// loaded. Such a tab reloads silently the next time it shows. Held by the
/// dashboard and cached, so a ride that ends before History opens counts too.
class StaleHistoryCubit extends HydratedCubit<Set<TripHistoryTab>> {
  StaleHistoryCubit() : super(const {});

  /// A ride left the Upcoming list: it may now be on any of the other tabs.
  void rideEnded() {
    final ended = {...TripHistoryTab.values}..remove(TripHistoryTab.upcoming);
    if (!state.containsAll(ended)) emit(ended);
  }

  /// [tab] was reloaded.
  void reloaded(TripHistoryTab tab) {
    if (state.contains(tab)) emit({...state}..remove(tab));
  }

  @override
  Set<TripHistoryTab>? fromJson(Map<String, dynamic> json) {
    final names = json['tabs'];
    if (names is! List) return null;
    return {
      for (final name in names.whereType<String>())
        ?TripHistoryTab.tryParse(name),
    };
  }

  @override
  Map<String, dynamic>? toJson(Set<TripHistoryTab> state) => {
    'tabs': [for (final tab in state) tab.name],
  };
}
