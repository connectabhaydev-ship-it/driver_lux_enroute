import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../args/verify_otp_args.dart';
import '../bloc/forgot_password/forgot_password_bloc.dart';
import '../widgets/auth_form_layout.dart';
import 'verify_otp_screen.dart';

/// Request a reset code by phone number, then verify it.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  static const String routeName = '/forgot-password';

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _phoneFocus = FocusNode();
  final _country = ValueNotifier(CountryPhones.defaultCountry);

  @override
  void dispose() {
    _phone.dispose();
    _phoneFocus.dispose();
    _country.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ForgotPasswordBloc>().add(
      ForgotPasswordSubmitted(mobile: _country.value.fullNumber(_phone.text)),
    );
  }

  void _onStatus(BuildContext context, ForgotPasswordState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.message ?? '';
      if (message.isNotEmpty) alertService.showSuccessMessage(message);
      context.push(
        VerifyOtpScreen.routeName,
        extra: VerifyOtpArgs(
          recipient: _country.value.fullNumber(_phone.text),
          purpose: OtpPurpose.resetPassword,
          channel: OtpChannel.phone,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<ForgotPasswordBloc>(),
      child: BlocListener<ForgotPasswordBloc, ForgotPasswordState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.forgotPasswordPage,
            title: l10n.kForgotPassword,
            subtitle: l10n.kForgotPasswordSubtitle,
            children: [
              FieldTitle(l10n.kPhoneNumber),
              Builder(
                builder: (context) => PhoneField(
                  key: AuthWidgetKeys.forgotPasswordPhoneField,
                  country: _country,
                  controller: _phone,
                  focusNode: _phoneFocus,
                  onFieldSubmitted: (_) => _submit(context),
                ),
              ),
              AppSpacing.vGapMd,
              BlocBuilder<ForgotPasswordBloc, ForgotPasswordState>(
                buildWhen: (a, b) => a.apiStatus != b.apiStatus,
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.forgotPasswordSendButton,
                  label: l10n.kSendVerificationCode,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
