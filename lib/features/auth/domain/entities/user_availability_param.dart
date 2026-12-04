import 'package:meta/meta.dart';

/// `POST /api/driver/verify`: is [email] / [mobile] already registered?
/// Sign-up checks both; a profile change checks only the new one.
@immutable
class UserAvailabilityParams {
  const UserAvailabilityParams({this.email, this.mobile})
    : assert(email != null || mobile != null, 'Pass email or mobile');

  final String? email;

  /// With country code.
  final String? mobile;
}
