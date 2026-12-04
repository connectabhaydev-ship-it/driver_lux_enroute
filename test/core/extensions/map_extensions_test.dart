import 'package:driver_lux_enroute/core/extensions/map_extensions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('removeNullOrEmpty drops null, blank, empty list and empty map', () {
    final body = <String, dynamic>{
      'a': 1,
      'b': null,
      'c': '  ',
      'd': <int>[],
      'e': <String, dynamic>{},
      'f': false,
      'g': 'x',
    }.removeNullOrEmpty();
    expect(body, {'a': 1, 'f': false, 'g': 'x'});
  });

  test('toStringMap drops nulls and stringifies values', () {
    expect(<String, dynamic>{'a': 1, 'b': null, 'c': true}.toStringMap(), {
      'a': '1',
      'c': 'true',
    });
  });
}
