import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../args/reset_password_args.dart';
import '../args/vehicle_details_args.dart';
import '../args/verify_otp_args.dart';
import '../bloc/verify_otp/verify_otp_bloc.dart';
import '../widgets/auth_form_layout.dart';
import 'reset_password_screen.dart';
import 'vehicle_details_screen.dart';

/// One common code screen for sign-up and password reset. Sign-up success
/// continues to [VehicleDetailsScreen], reset success to
/// [ResetPasswordScreen]; both with the verified `otpToken`.
class VerifyOtpScreen extends StatefulWidget {
  const VerifyOtpScreen({required this.args, super.key});

  static const String routeName = '/verify-otp';

  final VerifyOtpArgs args;

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _otp = TextEditingController();
  final _otpFocus = FocusNode();

  @override
  void dispose() {
    _otp.dispose();
    _otpFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<VerifyOtpBloc>().add(
      VerifyOtpSubmitted(
        mobile: widget.args.recipient,
        otp: _otp.text,
        purpose: widget.args.purpose,
      ),
    );
  }

  void _onStatus(BuildContext context, VerifyOtpState state) {
    final error = state.errorMessage ?? '';
    if (state.apiStatus.isError && error.isNotEmpty) {
      alertService.showErrorMessage(error);
    }
    final resent = state.resendMessage ?? '';
    if (resent.isNotEmpty) alertService.showSuccessMessage(resent);
    // No toast on verification success: the next screen is the feedback.
    final token = state.otpToken;
    if (!state.apiStatus.isSuccess || token == null) return;
    final signUp = widget.args.signUp;
    switch (widget.args.purpose) {
      case OtpPurpose.signUp when signUp != null:
        context.pushReplacement(
          VehicleDetailsScreen.routeName,
          extra: VehicleDetailsArgs(account: signUp.withOtpToken(token)),
        );
      case OtpPurpose.resetPassword:
        context.pushReplacement(
          ResetPasswordScreen.routeName,
          extra: ResetPasswordArgs(
            mobile: widget.args.recipient,
            resetToken: token,
          ),
        );
      case OtpPurpose.signUp || OtpPurpose.updateUser:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final channel = widget.args.channel;
    return BlocProvider(
      create: (_) => getIt<VerifyOtpBloc>(),
      child: BlocListener<VerifyOtpBloc, VerifyOtpState>(
        listenWhen: (a, b) =>
            a.apiStatus != b.apiStatus ||
            a.errorMessage != b.errorMessage ||
            a.resendMessage != b.resendMessage,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.verifyOtpPage,
            title: channel.verifyTitle(l10n),
            subtitle: l10n.kEnterCodeSentTo(
              AppConstants.otpLength,
              widget.args.recipient,
            ),
            children: [
              Builder(
                builder: (context) => OtpField(
                  controller: _otp,
                  focusNode: _otpFocus,
                  onCompleted: (_) => _submit(context),
                ),
              ),
              AppSpacing.vGapSm,
              Builder(
                builder: (context) => ResendCodeTimer(
                  onResend: () => context.read<VerifyOtpBloc>().add(
                    ResendOtpRequested(
                      mobile: widget.args.recipient,
                      purpose: widget.args.purpose,
                    ),
                  ),
                ),
              ),
              AppSpacing.vGapMd,
              BlocBuilder<VerifyOtpBloc, VerifyOtpState>(
                buildWhen: (a, b) => a.apiStatus != b.apiStatus,
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.verifyOtpVerifyButton,
                  label: l10n.kVerify,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
              AppSpacing.vGapMd,
              Center(
                child: AppTextLink(
                  key: AuthWidgetKeys.verifyOtpChangeLink,
                  text: channel.changeLabel(l10n),
                  onTap: () => context.pop(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
