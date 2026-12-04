import 'package:meta/meta.dart';

import '../../../../core/utils/json_utils.dart';
import '../../domain/entities/session_entity.dart';
import 'driver_model.dart';

/// Session as stored securely. Accepts `{data: {...}}` or a flat body.
@immutable
class SessionModel extends SessionEntity {
  const SessionModel({
    required super.accessToken,
    required super.refreshToken,
    required super.driver,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final body = JsonUtils.toMap(json['data']) ?? json;
    return SessionModel(
      accessToken: JsonUtils.toText(body['accessToken']) ?? '',
      refreshToken: JsonUtils.toText(body['refreshToken']) ?? '',
      driver: DriverModel.fromJson(JsonUtils.toMap(body['driver']) ?? const {}),
    );
  }

  factory SessionModel.fromEntity(SessionEntity e) => SessionModel(
    accessToken: e.accessToken,
    refreshToken: e.refreshToken,
    driver: e.driver,
  );

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'driver': DriverModel.fromEntity(driver).toJson(),
  };
}
