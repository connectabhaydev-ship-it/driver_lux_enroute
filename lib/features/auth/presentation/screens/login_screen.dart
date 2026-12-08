import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../config/env/environment_config.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../bloc/login/login_bloc.dart';
import '../widgets/auth_form_layout.dart';
import '../widgets/legal_links.dart';
import 'forgot_password_screen.dart';
import 'sign_up_screen.dart';

/// Email + password sign-in. On success the router leaves the auth screens.
/// A driver not approved yet gets the server's message.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  static const String routeName = '/login';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  // Debug builds prefill the test login from the env (empty otherwise).
  final _email = TextEditingController(
    text: EnvironmentConfig.instance.debugEmail,
  );
  final _password = TextEditingController(
    text: EnvironmentConfig.instance.debugPassword,
  );
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit(BuildContext context) {
    context.unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
      LoginSubmitted(email: _email.text, password: _password.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<LoginBloc>(),
      child: BlocListener<LoginBloc, LoginState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus && b.apiStatus.isError,
        listener: (_, state) =>
            alertService.showErrorMessage(state.errorMessage ?? ''),
        child: Form(
          key: _formKey,
          child: AuthFormLayout(
            pageKey: AuthWidgetKeys.loginPage,
            title: l10n.kWelcomeBack,
            subtitle: l10n.kDriverSignInSubtitle,
            children: [
              FieldTitle(l10n.kEmailAddress),
              EmailField(
                key: AuthWidgetKeys.loginEmailField,
                controller: _email,
                focusNode: _emailFocus,
                nextFocusNode: _passwordFocus,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPassword),
              Builder(
                builder: (context) => PasswordField(
                  key: AuthWidgetKeys.loginPasswordField,
                  controller: _password,
                  focusNode: _passwordFocus,
                  onFieldSubmitted: (_) => _submit(context),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppTextLink(
                  key: AuthWidgetKeys.loginForgotPasswordLink,
                  text: l10n.kForgotPassword,
                  onTap: () => context.push(ForgotPasswordScreen.routeName),
                ),
              ),
              AppSpacing.vGapMd,
              BlocBuilder<LoginBloc, LoginState>(
                buildWhen: (a, b) => a.apiStatus != b.apiStatus,
                builder: (context, state) => AppButton.primary(
                  key: AuthWidgetKeys.loginButton,
                  label: l10n.kLogin,
                  isLoading: state.apiStatus.isLoading,
                  onPressed: () => _submit(context),
                ),
              ),
              AppSpacing.vGapLg,
              AppRichTextLink(
                key: AuthWidgetKeys.loginSignUpLink,
                text: l10n.kNoAccount,
                linkText: l10n.kSignUp,
                onTap: () => context.pushReplacement(SignUpScreen.routeName),
              ),
              AppSpacing.vGapSm,
              const LegalLinks(),
            ],
          ),
        ),
      ),
    );
  }
}
