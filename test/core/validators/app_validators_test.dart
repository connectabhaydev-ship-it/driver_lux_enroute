import 'package:driver_lux_enroute/core/validators/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // No navigator in unit tests, so appL10n falls back to English.
  group('AppValidators', () {
    test('email', () {
      expect(AppValidators.email(''), 'Email is required');
      expect(AppValidators.email('not-an-email'), isNotNull);
      expect(AppValidators.email('a.b@mail.co.uk'), isNull);
      expect(AppValidators.email('  user@example.com  '), isNull);
    });

    test('password requires length, cases, digit and symbol', () {
      expect(AppValidators.password(''), 'Password is required');
      expect(AppValidators.password('password'), isNotNull);
      expect(AppValidators.password('Passw0rd!'), isNull);
    });

    test('confirmPassword must match', () {
      expect(AppValidators.confirmPassword('', 'Passw0rd!'), isNotNull);
      expect(
        AppValidators.confirmPassword('other', 'Passw0rd!'),
        'Passwords do not match',
      );
      expect(AppValidators.confirmPassword('Passw0rd!', 'Passw0rd!'), isNull);
    });

    test('newPassword cannot equal old one', () {
      expect(
        AppValidators.newPassword('Passw0rd!', oldPassword: 'Passw0rd!'),
        'New password cannot be the same as the old password',
      );
      expect(
        AppValidators.newPassword('N3wPass!', oldPassword: 'Passw0rd!'),
        isNull,
      );
    });

    test('name accepts unicode letters, hyphens and apostrophes', () {
      expect(AppValidators.name('José'), isNull);
      expect(AppValidators.name("Anne-Marie O'Neil"), isNull);
      expect(AppValidators.name('R2D2'), isNotNull);
    });

    test('mobile is 7 to 15 digits', () {
      expect(AppValidators.mobile('123456'), isNotNull);
      expect(AppValidators.mobile('9876543210'), isNull);
      expect(AppValidators.mobile('98765abc10'), isNotNull);
    });

    test('otp checks digits and length', () {
      expect(AppValidators.otp('12ab'), 'OTP must contain digits only');
      expect(AppValidators.otp('12'), 'OTP must be 4 digits long');
      expect(AppValidators.otp('1234'), isNull);
      expect(AppValidators.otp('123456', length: 6), isNull);
    });

    test('required', () {
      expect(AppValidators.required('   '), 'This field is required');
      expect(AppValidators.required('x'), isNull);
    });

    test('cardNumber: known network, its length, Luhn', () {
      expect(AppValidators.cardNumber(''), 'Card number is required');
      expect(AppValidators.cardNumber('4242-4242-4242-4242'), isNull);
      expect(AppValidators.cardNumber('5555 5555 5555 4444'), isNull);
      expect(AppValidators.cardNumber('378282246310005'), isNull); // Amex 15
      expect(AppValidators.cardNumber('4242-4242-4242-4241'), isNotNull);
      expect(AppValidators.cardNumber('4242-4242'), isNotNull);
      expect(AppValidators.cardNumber('0000-0000-0000-0000'), isNotNull);
    });

    test('cardExpiry: MM-YYYY, real month, not past', () {
      final now = DateTime(2026, 12, 2);
      expect(AppValidators.cardExpiry('', now: now), isNotNull);
      expect(AppValidators.cardExpiry('13-2030', now: now), isNotNull);
      expect(AppValidators.cardExpiry('1-2030', now: now), isNotNull);
      expect(
        AppValidators.cardExpiry('11-2026', now: now),
        'This card has expired',
      );
      expect(AppValidators.cardExpiry('12-2026', now: now), isNull);
      expect(AppValidators.cardExpiry('01-2030', now: now), isNull);
    });

    test('cvv: network length, else 3-4 digits', () {
      expect(AppValidators.cvv(''), 'CVV is required');
      expect(AppValidators.cvv('12'), isNotNull);
      expect(AppValidators.cvv('12a'), isNotNull);
      expect(AppValidators.cvv('123'), isNull);
      expect(AppValidators.cvv('1234'), isNull);
      expect(
        AppValidators.cvv('1234', cardNumber: '4242424242424242'),
        isNotNull,
      );
      expect(AppValidators.cvv('1234', cardNumber: '378282246310005'), isNull);
    });

    test('cardHolderName', () {
      expect(AppValidators.cardHolderName(''), 'Card holder name is required');
      expect(AppValidators.cardHolderName('Cameron Williamson'), isNull);
    });
  });
}
