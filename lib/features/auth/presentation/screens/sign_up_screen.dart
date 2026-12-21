import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/sign_up_param.dart';
import '../args/verify_otp_args.dart';
import '../bloc/sign_up/sign_up_bloc.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/legal_links.dart';
import 'login_screen.dart';
import 'verify_otp_screen.dart';

/// Sign-up step 1: account details; on success the phone code is verified
/// next, then Vehicle Details.
class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  static const String routeName = '/sign-up';

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _country = ValueNotifier(CountryPhones.defaultCountry);

  /// Picked profile photo (local path): widget-local form input.
  final _photo = ValueNotifier<String?>(null);

  /// Terms checkbox: widget-local form input (no setState).
  final _acceptedTerms = ValueNotifier<bool>(false);

  /// Create Account was tapped: the photo and terms show their errors
  /// inline from now on, with the fields' own errors.
  final _showErrors = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _country.dispose();
    _photo.dispose();
    _acceptedTerms.dispose();
    _showErrors.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    context.unfocus();
    final picked = await getIt<BaseFilePickerService>().pickImage(
      crop: const ImageCropOptions.avatar(),
    );
    if (picked != null && mounted) _photo.value = picked.path;
  }

  void _submit(BuildContext context) {
    context.unfocus();
    // Everything is checked in one pass, so all missing items show at once.
    _showErrors.value = true;
    final fieldsValid = _formKey.currentState!.validate();
    if (!fieldsValid || _photo.value == null || !_acceptedTerms.value) return;
    context.read<SignUpBloc>().add(SignUpSubmitted(_params));
  }

  SignUpParams get _params => SignUpParams(
    fullName: _name.text,
    email: _email.text,
    phone: _country.value.fullNumber(_phone.text),
    password: _password.text,
    dialCode: _country.value.dialCode,
    profilePicPath: _photo.value ?? '',
  );

  void _onStatus(BuildContext context, SignUpState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.message ?? '';
      if (message.isNotEmpty) alertService.showSuccessMessage(message);
      final params = _params;
      context.push(
        VerifyOtpScreen.routeName,
        extra: VerifyOtpArgs(
          recipient: params.phone,
          purpose: OtpPurpose.signUp,
          channel: OtpChannel.phone,
          signUp: params,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<SignUpBloc>(),
      child: BlocListener<SignUpBloc, SignUpState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.signUpPage,
            title: l10n.kCreateYourAccount,
            subtitle: l10n.kCreateAccountSubtitle,
            showBack: false,
            children: [
              Center(
                child: ValueListenableBuilder<String?>(
                  valueListenable: _photo,
                  builder: (_, path, _) => AppAvatar(
                    key: AuthWidgetKeys.signUpPhotoImage,
                    filePath: path,
                    size: AppSizes.avatarProfile,
                    onEdit: _pickPhoto,
                  ),
                ),
              ),
              _InlineError(
                textKey: AuthWidgetKeys.signUpPhotoErrorText,
                listenable: Listenable.merge([_showErrors, _photo]),
                visible: () => _showErrors.value && _photo.value == null,
                message: l10n.kDocumentRequired(l10n.kProfilePhoto),
                center: true,
              ),
              AppSpacing.vGapLg,
              FieldTitle(l10n.kFullName),
              NameField(
                key: AuthWidgetKeys.signUpFullNameField,
                controller: _name,
                focusNode: _nameFocus,
                nextFocusNode: _emailFocus,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kEmailAddress),
              EmailField(
                key: AuthWidgetKeys.signUpEmailField,
                controller: _email,
                focusNode: _emailFocus,
                nextFocusNode: _phoneFocus,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPhoneNumber),
              PhoneField(
                key: AuthWidgetKeys.signUpPhoneField,
                country: _country,
                controller: _phone,
                focusNode: _phoneFocus,
                nextFocusNode: _passwordFocus,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPassword),
              PasswordField(
                key: AuthWidgetKeys.signUpPasswordField,
                controller: _password,
                focusNode: _passwordFocus,
                validator: AppValidators.password,
                autofillHints: const [AutofillHints.newPassword],
              ),
              AppSpacing.vGapMd,
              ValueListenableBuilder<bool>(
                valueListenable: _acceptedTerms,
                builder: (_, accepted, _) => AppCheckbox(
                  key: AuthWidgetKeys.signUpTermsCheckbox,
                  value: accepted,
                  labelSpans: [
                    TextSpan(text: l10n.kAgreeToTermsPrefix),
                    AppCheckbox.link(
                      key: AuthWidgetKeys.signUpTermsLink,
                      text: l10n.kTermsAndConditions,
                      onTap: () => LegalLinks.open(
                        context,
                        StaticPage.termsAndConditions,
                      ),
                    ),
                    TextSpan(text: l10n.kAgreeToTermsJoin),
                    AppCheckbox.link(
                      key: AuthWidgetKeys.signUpPrivacyLink,
                      text: l10n.kPrivacyPolicy,
                      onTap: () =>
                          LegalLinks.open(context, StaticPage.privacyPolicy),
                    ),
                    TextSpan(text: l10n.kAgreeToTermsSuffix),
                  ],
                  onChanged: (value) => _acceptedTerms.value = value,
                ),
              ),
              _InlineError(
                textKey: AuthWidgetKeys.signUpTermsErrorText,
                listenable: Listenable.merge([_showErrors, _acceptedTerms]),
                visible: () => _showErrors.value && !_acceptedTerms.value,
                message: l10n.kAcceptTermsRequired,
              ),
              AppSpacing.vGapMd,
              BlocBuilder<SignUpBloc, SignUpState>(
                buildWhen: (a, b) => a.apiStatus != b.apiStatus,
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.signUpCreateAccountButton,
                  label: l10n.kCreateAccount,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
              AppSpacing.vGapLg,
              AppRichTextLink(
                key: AuthWidgetKeys.signUpLoginLink,
                text: l10n.kHaveAccount,
                linkText: l10n.kLogIn,
                onTap: () => context.pushReplacement(LoginScreen.routeName),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A required item's error under it (photo, terms), shown like a field's
/// validator error once Create Account was tapped.
class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.listenable,
    required this.visible,
    required this.message,
    required this.textKey,
    this.center = false,
  });

  /// On the error text, so it is found only while the error shows.
  final Key textKey;
  final Listenable listenable;
  final bool Function() visible;
  final String message;
  final bool center;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: listenable,
    builder: (context, _) => visible()
        ? Padding(
            padding: AppSpacing.vXs,
            child: Text(
              message,
              key: textKey,
              textAlign: center ? TextAlign.center : TextAlign.start,
              style: context.text.bodySmall?.copyWith(
                color: context.colors.error,
              ),
            ),
          )
        : const SizedBox.shrink(),
  );
}
