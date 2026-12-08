import 'package:meta/meta.dart';

import '../../../../core/enums/enums.dart';
import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/fare_breakdown_item.dart';

/// A `payableAmountBreakdown[]` / `estimatedAmountBreakdown[]` item, also the
/// cache shape (same keys).
@immutable
class FareBreakdownItemModel extends FareBreakdownItem {
  const FareBreakdownItemModel({
    required super.amount,
    super.type,
    super.isCalculated,
    super.timeTakenMins,
    super.milesCovered,
  });

  factory FareBreakdownItemModel.fromJson(Map<String, dynamic> json) =>
      FareBreakdownItemModel(
        type: FareComponentType.fromApi(json['type'] as String?),
        amount: JsonUtils.toNum(json['amount']) ?? 0,
        isCalculated: JsonUtils.toBool(json['isCalculated']),
        timeTakenMins: JsonUtils.toNum(json['timeTakenMins']),
        milesCovered: JsonUtils.toNum(json['milesCovered']),
      );

  factory FareBreakdownItemModel.fromEntity(FareBreakdownItem e) =>
      FareBreakdownItemModel(
        type: e.type,
        amount: e.amount,
        isCalculated: e.isCalculated,
        timeTakenMins: e.timeTakenMins,
        milesCovered: e.milesCovered,
      );

  Map<String, dynamic> toJson() => {
    'type': type?.name,
    'amount': amount,
    'isCalculated': isCalculated,
    'timeTakenMins': timeTakenMins,
    'milesCovered': milesCovered,
  };

  static List<FareBreakdownItem> listFromJson(Object? json) => [
    for (final item in JsonUtils.toMapList(json))
      FareBreakdownItemModel.fromJson(item),
  ];

  static List<Map<String, dynamic>> listToJson(
    List<FareBreakdownItem> items,
  ) => [
    for (final item in items) FareBreakdownItemModel.fromEntity(item).toJson(),
  ];
}
