import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/validators/app_validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../bloc/change_password/change_password_cubit.dart';

/// Change Password: current, new and confirm-new password, "Save Changes".
class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  static const String routeName = '/settings/$path';

  /// Path segment, relative to the parent route.
  static const String path = 'change-password';

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirm = TextEditingController();
  final _currentFocus = FocusNode();
  final _newFocus = FocusNode();
  final _confirmFocus = FocusNode();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirm.dispose();
    _currentFocus.dispose();
    _newFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  void _save(BuildContext context) {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<ChangePasswordCubit>().submit(
      oldPassword: _current.text,
      newPassword: _new.text,
    );
  }

  void _onStatus(BuildContext context, ChangePasswordState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kPasswordChanged : message,
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ChangePasswordCubit>(),
      child: BlocListener<ChangePasswordCubit, ChangePasswordState>(
        listenWhen: (a, b) => a != b,
        listener: _onStatus,
        child: Builder(builder: _buildPage),
      ),
    );
  }

  Widget _buildPage(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: SettingsWidgetKeys.changePasswordPage,
      appBar: AppAppBar(title: l10n.kChangePassword),
      scrollable: true,
      bottomAction: BlocBuilder<ChangePasswordCubit, ChangePasswordState>(
        buildWhen: (previous, current) =>
            previous.apiStatus != current.apiStatus,
        builder: (context, state) => AppButton.primary(
          key: SettingsWidgetKeys.changePasswordSaveButton,
          label: l10n.kSaveChanges,
          isLoading: state.apiStatus.isLoading,
          onPressed: () => _save(context),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.vGapLg,
            FieldTitle(l10n.kCurrentPassword),
            PasswordField(
              key: SettingsWidgetKeys.changePasswordCurrentField,
              toggleKey: SettingsWidgetKeys.changePasswordCurrentToggle,
              controller: _current,
              focusNode: _currentFocus,
              nextFocusNode: _newFocus,
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kNewPassword),
            PasswordField(
              key: SettingsWidgetKeys.changePasswordNewField,
              toggleKey: SettingsWidgetKeys.changePasswordNewToggle,
              controller: _new,
              focusNode: _newFocus,
              nextFocusNode: _confirmFocus,
              validator: (v) =>
                  AppValidators.newPassword(v, oldPassword: _current.text),
              autofillHints: const [AutofillHints.newPassword],
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kConfirmNewPassword),
            PasswordField.confirm(
              key: SettingsWidgetKeys.changePasswordConfirmField,
              toggleKey: SettingsWidgetKeys.changePasswordConfirmToggle,
              passwordController: _new,
              controller: _confirm,
              focusNode: _confirmFocus,
              hintText: l10n.kEnterYourPassword,
              onFieldSubmitted: (_) => _save(context),
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
