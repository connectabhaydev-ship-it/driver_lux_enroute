import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/features/rides/domain/use_cases/rides_use_case.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../support/fake_rides_repository.dart';

void main() {
  late FakeRidesRepository repository;
  late RidesUseCase useCase;

  setUp(() {
    repository = FakeRidesRepository();
    useCase = RidesUseCase(repository);
  });

  test('Upcoming: time=future, soonest pickup first', () async {
    await useCase.getUpcoming();
    expect(repository.calls.single, 'list:future:0');
    expect(repository.lastSort, (BookingSortBy.scheduledDate, SortOrder.asc));
  });

  test('History tabs keep one sort per list', () async {
    final expected = {
      TripHistoryTab.ongoing: (
        'list:present:20',
        (BookingSortBy.scheduledDate, SortOrder.asc),
      ),
      TripHistoryTab.completed: (
        'list:completed:20',
        (BookingSortBy.scheduledDate, SortOrder.desc),
      ),
      TripHistoryTab.cancelled: (
        'list:cancelled:20',
        (BookingSortBy.updatedDate, SortOrder.desc),
      ),
    };
    for (final MapEntry(key: tab, value: (call, sort)) in expected.entries) {
      await useCase.getHistory(tab, offset: 20);
      expect(repository.calls.last, call);
      expect(repository.lastSort, sort, reason: tab.name);
    }
  });
}
