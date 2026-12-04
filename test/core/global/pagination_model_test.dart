import 'package:driver_lux_enroute/core/global/global.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromJson parses ints and numeric strings', () {
    final model = PaginationModel.fromJson(const {
      'total': '45',
      'page': 2,
      'limit': 20.0,
      'totalPages': '3',
    });
    expect(model.total, 45);
    expect(model.page, 2);
    expect(model.limit, 20);
    expect(model.totalPages, 3);
  });

  test('fromJson(null) returns defaults', () {
    const defaults = PaginationModel();
    final model = PaginationModel.fromJson(null);
    expect(model.page, defaults.page);
    expect(model.limit, defaults.limit);
  });

  test('hasMorePages while page <= totalPages', () {
    expect(const PaginationModel(page: 3, totalPages: 3).hasMorePages, isTrue);
    expect(const PaginationModel(page: 4, totalPages: 3).hasMorePages, isFalse);
  });
}
