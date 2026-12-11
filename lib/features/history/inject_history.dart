import '../../core/enums/enums.dart';
import '../../injection_container.dart';
import 'presentation/bloc/history_rides_cubit.dart';
import 'presentation/bloc/stale_history_cubit.dart';

/// History feature: one ride-list cubit per tab (factory; the rides data
/// layer comes from `injectRides`) and the tabs due a reload.
void injectHistory() {
  getIt
    ..registerFactory(StaleHistoryCubit.new)
    ..registerFactoryParam<HistoryRidesCubit, TripHistoryTab, void>(
      (tab, _) => HistoryRidesCubit(tab: tab, ridesUseCase: getIt()),
    );
}
