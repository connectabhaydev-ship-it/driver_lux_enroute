import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('returns the value as Right', () async {
    expect((await guardCall(() async => 1)).getOrElse(() => 0), 1);
  });

  test('keeps a thrown Exception as Left', () async {
    final result = await guardCall<int>(
      () async => throw const NotFoundException('x'),
    );
    expect(result.swap().getOrElse(Exception.new), isA<NotFoundException>());
  });

  test('folds a parse Error into a DataFormatException', () async {
    final result = await guardCall<int>(() async => ('' as dynamic) as int);
    expect(result.swap().getOrElse(Exception.new), isA<DataFormatException>());
  });
}
