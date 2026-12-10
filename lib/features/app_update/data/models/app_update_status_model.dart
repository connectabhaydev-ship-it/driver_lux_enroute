import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/app_update_status.dart';

/// `{ forceUpdate, optionalUpdate, message }` of `GET /api/version/check`.
@immutable
class AppUpdateStatusModel extends AppUpdateStatus {
  const AppUpdateStatusModel({
    super.forceUpdate,
    super.optionalUpdate,
    super.message,
  });

  factory AppUpdateStatusModel.fromJson(Map<String, dynamic> json) =>
      AppUpdateStatusModel(
        forceUpdate: JsonUtils.toBool(json['forceUpdate']),
        optionalUpdate: JsonUtils.toBool(json['optionalUpdate']),
        message: JsonUtils.toText(json['message']),
      );

  Map<String, dynamic> toJson() => {
    'forceUpdate': forceUpdate,
    'optionalUpdate': optionalUpdate,
    'message': message,
  };
}
