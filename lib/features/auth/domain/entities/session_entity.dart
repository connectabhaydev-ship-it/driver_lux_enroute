import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';

import 'driver_entity.dart';

/// A signed-in session: tokens + the driver.
@immutable
class SessionEntity extends Equatable {
  const SessionEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.driver,
  });

  final String accessToken;
  final String refreshToken;
  final DriverEntity driver;

  SessionEntity copyWith({
    String? accessToken,
    String? refreshToken,
    DriverEntity? driver,
  }) => SessionEntity(
    accessToken: accessToken ?? this.accessToken,
    refreshToken: refreshToken ?? this.refreshToken,
    driver: driver ?? this.driver,
  );

  @override
  List<Object?> get props => [accessToken, refreshToken, driver];
}
