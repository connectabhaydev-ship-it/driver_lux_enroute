import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../extensions/context_extensions.dart';
import '../../utils/date_time_utils.dart';
import '../../widget_keys/widget_keys.dart';
import '../links/app_text_link.dart';

/// Under an [OtpField] (design: "Resend code in 00:30"): counts down, then
/// shows a "Resend code" link. Tapping it calls [onResend] and restarts.
class ResendCodeTimer extends StatefulWidget {
  const ResendCodeTimer({
    required this.onResend,
    this.wait = AppConstants.otpResendWait,
    super.key,
  });

  final VoidCallback onResend;
  final Duration wait;

  @override
  State<ResendCodeTimer> createState() => _ResendCodeTimerState();
}

class _ResendCodeTimerState extends State<ResendCodeTimer> {
  late final ValueNotifier<int> _secondsLeft = ValueNotifier(
    widget.wait.inSeconds,
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    _secondsLeft.value = widget.wait.inSeconds;
    _timer = Timer.periodic(AppConstants.countdownTick, (timer) {
      if (_secondsLeft.value <= 1) timer.cancel();
      _secondsLeft.value = _secondsLeft.value - 1;
    });
  }

  void _resend() {
    widget.onResend();
    _start();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _secondsLeft.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ValueListenableBuilder<int>(
      valueListenable: _secondsLeft,
      builder: (context, seconds, _) {
        if (seconds <= 0) {
          return AppTextLink(
            key: CommonWidgetKeys.resendCodeButton,
            text: l10n.kResendCode,
            onTap: _resend,
          );
        }
        final style = context.text.bodyMedium;
        return Text.rich(
          key: CommonWidgetKeys.resendCountdown,
          TextSpan(
            style: style?.copyWith(color: context.colors.onSurfaceVariant),
            children: [
              TextSpan(text: '${l10n.kResendCodeIn} '),
              TextSpan(
                text: DateTimeUtils.formatSeconds(seconds),
                style: style?.copyWith(color: context.colors.tertiary),
              ),
            ],
          ),
        );
      },
    );
  }
}
