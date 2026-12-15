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

  test(
    'Upcoming sorts by pickup; finished tabs keep the server order',
    () async {
      final expected = {
        TripHistoryTab.upcoming: (
          'list:future:20',
          (BookingSortBy.scheduledDate, SortOrder.asc),
        ),
        TripHistoryTab.completed: ('list:completed:20', (null, null)),
        TripHistoryTab.cancelled: ('list:cancelled:20', (null, null)),
      };
      for (final MapEntry(key: tab, value: (call, sort)) in expected.entries) {
        await useCase.getHistory(tab, offset: 20);
        expect(repository.calls.last, call);
        expect(repository.lastSort, sort, reason: tab.name);
      }
    },
  );

  test('Ongoing asks for time=present by pickup', () async {
    await useCase.getOngoing(offset: 20);
    expect(repository.calls, ['list:present:20']);
    expect(repository.lastSort, (BookingSortBy.scheduledDate, SortOrder.asc));
  });
}
