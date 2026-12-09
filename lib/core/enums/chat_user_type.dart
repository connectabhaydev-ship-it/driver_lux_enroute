import '../utils/enum_utils.dart';

/// Who sent a chat message (`userType`): the rider (`user`) or the driver.
enum ChatUserType {
  user,
  driver;

  /// The API value, or null when unknown.
  static ChatUserType? fromApi(String? value) =>
      EnumUtils.fromBackendKey(values, value, (t) => t.name);
}
