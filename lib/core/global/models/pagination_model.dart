import 'package:meta/meta.dart';

import '../../constants/app_constants.dart';

/// Pagination meta returned with list endpoints
/// (`{total, page, limit, totalPages}`; numbers may arrive as strings).
@immutable
class PaginationModel {
  const PaginationModel({
    this.total,
    this.page = AppConstants.defaultPage,
    this.limit = AppConstants.defaultPageSize,
    this.totalPages = 1,
  });

  factory PaginationModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const PaginationModel();
    return PaginationModel(
      total: _toInt(json['total']),
      page: _toInt(json['page']),
      limit: _toInt(json['limit']),
      totalPages: _toInt(json['totalPages']),
    );
  }

  final int? total;

  /// The page to request next. Blocs increment it after each successful fetch,
  /// so more pages remain while `page <= totalPages`.
  final int? page;
  final int? limit;
  final int? totalPages;

  bool get hasMorePages =>
      page != null && totalPages != null && page! <= totalPages!;

  static int? _toInt(Object? value) => switch (value) {
    final int v => v,
    final num v => v.toInt(),
    final String v => int.tryParse(v),
    _ => null,
  };

  Map<String, dynamic> toJson() => {
    'total': total,
    'page': page,
    'limit': limit,
    'totalPages': totalPages,
  };

  PaginationModel copyWith({
    int? total,
    int? page,
    int? limit,
    int? totalPages,
  }) => PaginationModel(
    total: total ?? this.total,
    page: page ?? this.page,
    limit: limit ?? this.limit,
    totalPages: totalPages ?? this.totalPages,
  );

  @override
  String toString() =>
      'PaginationModel{total: $total, page: $page, limit: $limit, totalPages: $totalPages}';
}
