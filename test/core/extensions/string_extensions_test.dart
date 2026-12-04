import 'package:driver_lux_enroute/core/extensions/extensions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toApiMobile adds one leading plus', () {
    expect(' 15551234567 '.toApiMobile, '+15551234567');
    expect('+15551234567'.toApiMobile, '+15551234567');
  });
}
