import 'package:driver_lux_enroute/core/validators/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // No navigator in unit tests, so appL10n falls back to English.
  group('VehicleValidators', () {
    test('picks the rules by dial code', () {
      expect(VehicleValidators.forDialCode('+1'), isA<UsVehicleValidators>());
      expect(
        VehicleValidators.forDialCode('+91'),
        isNot(isA<UsVehicleValidators>()),
      );
    });

    test('US plate: 1–8 letters/digits, one space or hyphen between', () {
      const us = UsVehicleValidators();
      expect(
        us.plateNumber(''),
        'Please enter your Vehicle Registration Plate Number.',
      );
      expect(us.plateNumber('7ABC123'), isNull);
      expect(us.plateNumber('ABC-1234'), isNull);
      expect(us.plateNumber(' 7ABC 123 '), isNull);
      expect(us.plateNumber('ABCD12345'), isNotNull);
      expect(us.plateNumber('AB--12'), isNotNull);
      expect(us.plateNumber('AB_12'), isNotNull);
      // The general rules allow longer plates.
      expect(const VehicleValidators().plateNumber('ABCD12345'), isNull);
    });

    test('make is required; model and registration are optional', () {
      const us = UsVehicleValidators();
      expect(us.make(' '), 'Please enter your Vehicle Make.');
      expect(us.make('Mercedes-Benz'), isNull);
      expect(us.make('9Lives'), isNotNull);
      expect(us.model(''), isNull);
      expect(us.model('F-150'), isNull);
      expect(us.model('E@Class'), isNotNull);
      expect(us.registrationNumber(''), isNull);
      expect(us.registrationNumber('ABC123'), isNull);
      expect(us.registrationNumber('AB1'), isNotNull);
    });
  });
}
