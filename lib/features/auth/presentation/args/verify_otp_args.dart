import 'package:flutter/foundation.dart';

import '../../../../core/enums/enums.dart';
import '../../domain/entities/sign_up_param.dart';

/// Route `extra` for [VerifyOtpScreen] (one common verify screen).
@immutable
class VerifyOtpArgs {
  const VerifyOtpArgs({
    required this.recipient,
    required this.purpose,
    this.channel = OtpChannel.email,
    this.signUp,
  });

  /// Email or phone number the code was sent to (see [channel]).
  final String recipient;
  final OtpPurpose purpose;
  final OtpChannel channel;

  /// The sign-up form, passed on to Vehicle Details with the verified
  /// token ([OtpPurpose.signUp] only).
  final SignUpParams? signUp;
}
