import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';
import '../../../../injection_container.dart';
import '../bloc/change_contact/change_contact_cubit.dart';

/// "Change email" / "Change phone number" dialog (Edit Driver Details), in the
/// shared [AppDialogFrame].
/// New email / number → `DU` code sent to it → verify, which saves.
/// Returns `true` once saved (the session already holds the new value).
class ChangeContactDialog extends StatefulWidget {
  const ChangeContactDialog({
    required this.channel,
    this.currentPhone,
    super.key,
  });

  /// Which contact is changed.
  final OtpChannel channel;

  /// Current number, only to preselect its country.
  final String? currentPhone;

  static Future<bool?> show(
    BuildContext context, {
    required OtpChannel channel,
    String? currentPhone,
  }) => showDialog<bool>(
    context: context,
    builder: (_) => BlocProvider(
      create: (_) => getIt<ChangeContactCubit>(),
      child: ChangeContactDialog(channel: channel, currentPhone: currentPhone),
    ),
  );

  @override
  State<ChangeContactDialog> createState() => _ChangeContactDialogState();
}

class _ChangeContactDialogState extends State<ChangeContactDialog> {
  final _formKey = GlobalKey<FormState>();
  final _value = TextEditingController();
  final _valueFocus = FocusNode();
  final _otp = TextEditingController();
  final _otpFocus = FocusNode();
  late final ValueNotifier<CountryPhoneMetadata> _country = ValueNotifier(
    CountryPhones.split(widget.currentPhone).country,
  );

  bool get _isEmail => widget.channel.isEmail;

  @override
  void dispose() {
    _value.dispose();
    _valueFocus.dispose();
    _otp.dispose();
    _otpFocus.dispose();
    _country.dispose();
    super.dispose();
  }

  void _submitValue() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.unfocus();
    context.read<ChangeContactCubit>().sendCode(
      widget.channel,
      _isEmail ? _value.text : _country.value.fullNumber(_value.text),
    );
  }

  void _verify() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.unfocus();
    context.read<ChangeContactCubit>().verifyCode(_otp.text);
  }

  void _editValue() {
    _otp.clear();
    context.read<ChangeContactCubit>().editValue();
  }

  void _onState(BuildContext context, ChangeContactState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    final sent = state.codeSentMessage ?? '';
    if (sent.isNotEmpty) alertService.showSuccessMessage(sent);
    if (state.apiStatus.isSuccess) {
      final saved = state.savedMessage ?? '';
      alertService.showSuccessMessage(
        saved.isEmpty ? context.l10n.kProfileUpdated : saved,
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ChangeContactCubit, ChangeContactState>(
      listenWhen: (a, b) =>
          a.apiStatus != b.apiStatus ||
          a.errorMessage != b.errorMessage ||
          a.codeSentMessage != b.codeSentMessage,
      listener: _onState,
      builder: (context, state) {
        final verifying = state.step.isVerifyCode;
        return AppDialogFrame(
          key: SettingsWidgetKeys.changeContactDialog,
          closeKey: SettingsWidgetKeys.changeContactCloseButton,
          icon: AppDialogBadge(
            icon: UniversalImage(
              path: _isEmail
                  ? Assets.svgs.emailChange.path
                  : Assets.svgs.phoneChange.path,
            ),
          ),
          title: widget.channel.changeLabel(l10n),
          message: verifying
              ? l10n.kEnterCodeSentTo(AppConstants.otpLength, state.value ?? '')
              : _isEmail
              ? l10n.kChangeEmailHint
              : l10n.kChangePhoneHint,
          child: Form(
            key: _formKey,
            child: verifying
                ? _codeStep(context, state)
                : _valueStep(context, state),
          ),
        );
      },
    );
  }

  Widget _valueStep(BuildContext context, ChangeContactState state) {
    final l10n = context.l10n;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FieldTitle(_isEmail ? l10n.kNewEmailAddress : l10n.kPhoneNumber),
        if (_isEmail)
          EmailField(
            key: SettingsWidgetKeys.changeContactEmailField,
            controller: _value,
            focusNode: _valueFocus,
            onFieldSubmitted: (_) => _submitValue(),
          )
        else
          PhoneField(
            key: SettingsWidgetKeys.changeContactPhoneField,
            country: _country,
            controller: _value,
            focusNode: _valueFocus,
            onFieldSubmitted: (_) => _submitValue(),
          ),
        AppSpacing.vGapLg,
        AppButton.primary(
          key: SettingsWidgetKeys.changeContactSendCodeButton,
          label: l10n.kSendCode,
          isLoading: state.apiStatus.isLoading,
          onPressed: _submitValue,
        ),
      ],
    );
  }

  Widget _codeStep(BuildContext context, ChangeContactState state) {
    final l10n = context.l10n;
    final cubit = context.read<ChangeContactCubit>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OtpField(
          key: SettingsWidgetKeys.changeContactOtpField,
          controller: _otp,
          focusNode: _otpFocus,
          onCompleted: (_) => _verify(),
        ),
        AppSpacing.vGapSm,
        ResendCodeTimer(onResend: cubit.resendCode),
        AppSpacing.vGapMd,
        AppButton.primary(
          key: SettingsWidgetKeys.changeContactVerifyButton,
          label: l10n.kVerify,
          isLoading: state.apiStatus.isLoading,
          onPressed: _verify,
        ),
        AppSpacing.vGapMd,
        Center(
          child: AppTextLink(
            key: SettingsWidgetKeys.changeContactEditNumberLink,
            text: widget.channel.editLabel(l10n),
            onTap: _editValue,
          ),
        ),
      ],
    );
  }
}
