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

    test('make is required; model is optional', () {
      const us = UsVehicleValidators();
      expect(us.make(' '), 'Please enter your Vehicle Make.');
      expect(us.make('Mercedes-Benz'), isNull);
      expect(us.make('9Lives'), isNotNull);
      expect(us.model(''), isNull);
      expect(us.model('F-150'), isNull);
      expect(us.model('E@Class'), isNotNull);
    });

    test('VIN: optional; 17 letters/digits without I, O or Q, everywhere', () {
      for (final rules in const [UsVehicleValidators(), VehicleValidators()]) {
        expect(rules.registrationNumber(''), isNull);
        expect(rules.registrationNumber('1HGCM82633A004352'), isNull);
        expect(rules.registrationNumber(' 1hgcm82633a004352 '), isNull);
        // 16 and 18 characters.
        expect(rules.registrationNumber('1HGCM82633A00435'), isNotNull);
        expect(rules.registrationNumber('1HGCM82633A0043521'), isNotNull);
        for (final bad in ['I', 'O', 'Q', 'i', 'o', 'q', '-', ' ']) {
          expect(
            rules.registrationNumber('1HGCM826${bad}3A004352'),
            isNotNull,
            reason: bad,
          );
        }
      }
    });
  });
}
