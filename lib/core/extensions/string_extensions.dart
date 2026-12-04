import '../constants/app_strings.dart';

extension StringX on String {
  /// A mobile number as the API expects it: trimmed, with one leading `+`
  /// (`15551234567` → `+15551234567`). The phone field accepts digits only.
  String get toApiMobile {
    final digits = trim();
    return digits.startsWith(AppStrings.phonePlus)
        ? digits
        : '${AppStrings.phonePlus}$digits';
  }
}
