import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:flutter_test/flutter_test.dart';

String? _parse(Object? data) => ApiErrorParser.message(
  Response<dynamic>(requestOptions: RequestOptions(), data: data),
);

void main() {
  test('prefers the reason in `data` over a generic `message`', () {
    expect(
      _parse({
        'statusCode': 400,
        'message': 'Failure',
        'data': 'Invalid credentials!',
      }),
      'Invalid credentials!',
    );
  });

  test('reads `data.message` when `data` is an object', () {
    expect(
      _parse({
        'message': 'Failure',
        'data': {'message': 'Account is inactive'},
      }),
      'Account is inactive',
    );
  });

  test('falls back to `message` when `data` has no reason', () {
    expect(
      _parse({'message': 'Bad input', 'data': <String, dynamic>{}}),
      'Bad input',
    );
    expect(_parse({'message': 'Bad input', 'data': '  '}), 'Bad input');
  });

  test('still reads `errors` maps and returns null for unknown bodies', () {
    expect(
      _parse({
        'errors': {
          'email': ['Email is taken'],
        },
      }),
      'Email is taken',
    );
    expect(_parse('oops'), isNull);
  });

  test('reads the machine-readable `code`', () {
    String? code(Object? data) => ApiErrorParser.code(
      Response<dynamic>(requestOptions: RequestOptions(), data: data),
    );
    expect(
      code({
        'statusCode': 409,
        'message': 'Failure',
        'code': 'OFFER_TAKEN',
        'data': 'Another driver accepted this ride.',
      }),
      'OFFER_TAKEN',
    );
    expect(code({'message': 'Failure'}), isNull);
    expect(code('oops'), isNull);
  });
}
