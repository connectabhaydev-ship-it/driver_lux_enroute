import '../localization/l10n/app_localizations.dart';

/// Where the code was sent; picks the "Change email / phone" link text.
enum OtpChannel {
  email,
  phone;

  bool get isEmail => this == email;
}

/// UI text for [OtpChannel].
extension OtpChannelX on OtpChannel {
  /// "Verify your email" / "Verify your phone".
  String verifyTitle(AppLocalizations l10n) =>
      isEmail ? l10n.kVerifyYourEmail : l10n.kVerifyYourPhone;

  /// "Change email" / "Change phone number".
  String changeLabel(AppLocalizations l10n) =>
      isEmail ? l10n.kChangeEmail : l10n.kChangePhoneNumber;

  /// "Edit email" / "Edit number": back to entering the new value.
  String editLabel(AppLocalizations l10n) =>
      isEmail ? l10n.kEditEmail : l10n.kEditNumber;
}
