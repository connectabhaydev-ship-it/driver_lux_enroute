import 'package:meta/meta.dart';

import '../../../auth/domain/entities/driver_entity.dart';

/// The saved driver (merged into the session) and the server's readable
/// message (`''` when it only says "Success").
@immutable
class ProfileUpdateResult {
  const ProfileUpdateResult({required this.driver, required this.message});

  final DriverEntity driver;
  final String message;
}
