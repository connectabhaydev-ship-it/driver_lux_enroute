import 'package:driver_lux_enroute/core/constants/app_constants.dart';
import 'package:driver_lux_enroute/core/utils/utils.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('GroupedDigitsFormatter', () {
    const card = GroupedDigitsFormatter(AppConstants.cardNumberGroups);
    const expiry = GroupedDigitsFormatter(AppConstants.cardExpiryGroups);

    test('format groups digits, drops non-digits and extras', () {
      expect(card.format('1234567890123456789'), '1234-5678-9012-3456');
      expect(card.format('1234'), '1234');
      expect(card.format('12345'), '1234-5');
      expect(expiry.format('12/2030'), '12-2030');
      expect(card.format(''), '');
    });

    test('typing keeps the cursor after the last digit', () {
      final out = card.formatEditUpdate(
        TextEditingValue.empty,
        const TextEditingValue(
          text: '12345',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(out.text, '1234-5');
      expect(out.selection.end, 6);
    });

    test('backspace after a group does not stick on the separator', () {
      final out = card.formatEditUpdate(
        const TextEditingValue(text: '1234-5'),
        const TextEditingValue(
          text: '1234-',
          selection: TextSelection.collapsed(offset: 5),
        ),
      );
      expect(out.text, '1234');
      expect(out.selection.end, 4);
    });
  });

  group('CardUtils.detect', () {
    test('known networks', () {
      expect(CardUtils.detect('4242-4242')?.id, 'visa');
      expect(CardUtils.detect('5555')?.id, 'mastercard');
      final amex = CardUtils.detect('3782');
      expect(amex?.id, 'american_express');
      expect(amex?.cvvLength, 4);
    });

    test('empty or unknown is null', () {
      expect(CardUtils.detect(''), isNull);
      expect(CardUtils.detect('0000'), isNull);
    });
  });
}
