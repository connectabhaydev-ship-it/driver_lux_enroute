import '../../core/enums/enums.dart';
import '../../injection_container.dart';
import 'presentation/bloc/history_rides_cubit.dart';

/// History feature: one ride-list cubit per tab (factory; the rides data
/// layer comes from `injectRides`).
void injectHistory() {
  getIt.registerFactoryParam<HistoryRidesCubit, TripHistoryTab, void>(
    (tab, _) => HistoryRidesCubit(tab: tab, ridesUseCase: getIt()),
  );
}
