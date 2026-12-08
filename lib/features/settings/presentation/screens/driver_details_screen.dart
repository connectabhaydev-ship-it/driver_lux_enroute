import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../auth/domain/entities/driver_entity.dart';
import '../../domain/entities/update_profile_param.dart';
import '../bloc/driver_details/driver_details_cubit.dart';
import '../widgets/change_contact_dialog.dart';

/// Driver Details (read-only, "Edit" action) and its edit mode ([editing],
/// "Save Changes"): one screen so the form is defined once.
class DriverDetailsScreen extends StatelessWidget {
  const DriverDetailsScreen({this.editing = false, super.key});

  static const String routeName = '/settings/$path';
  static const String editRouteName = '$routeName/$editPath';

  /// Path segments, relative to the parent route.
  static const String path = 'driver-details';
  static const String editPath = 'edit';

  final bool editing;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => getIt<DriverDetailsCubit>(),
    child: _DriverDetailsView(editing: editing),
  );
}

class _DriverDetailsView extends StatefulWidget {
  const _DriverDetailsView({required this.editing});

  final bool editing;

  @override
  State<_DriverDetailsView> createState() => _DriverDetailsViewState();
}

class _DriverDetailsViewState extends State<_DriverDetailsView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  late final ValueNotifier<CountryPhoneMetadata> _country;
  final _nameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    final driver = context.read<DriverDetailsCubit>().state.driver;
    _country = ValueNotifier(CountryPhones.split(driver?.mobile).country);
    _fill(driver);
  }

  /// Shows [driver]'s values in the fields.
  void _fill(DriverEntity? driver) {
    _name.text = driver?.fullName ?? '';
    _fillContact(driver);
  }

  /// Email and phone only, so an edited name isn't overwritten after a
  /// contact change.
  void _fillContact(DriverEntity? driver) {
    _email.text = driver?.email ?? '';
    final phone = CountryPhones.split(driver?.mobile);
    _country.value = phone.country;
    _phone.text = phone.nationalNumber;
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _nameFocus.dispose();
    _country.dispose();
    super.dispose();
  }

  /// Edit saves to the stored session; show it on return (no API call).
  Future<void> _openEdit() async {
    await context.push(DriverDetailsScreen.editRouteName);
    if (mounted) context.read<DriverDetailsCubit>().syncFromSession();
  }

  /// Email / phone change in a dialog (saved there); show the stored result.
  Future<void> _changeContact(OtpChannel channel) async {
    context.unfocus();
    final cubit = context.read<DriverDetailsCubit>();
    final saved = await ChangeContactDialog.show(
      context,
      channel: channel,
      currentPhone: cubit.state.driver?.mobile,
    );
    if (saved ?? false) cubit.syncFromSession();
  }

  /// Camera / gallery dialog → crop → upload → save the URL (`PUT`).
  Future<void> _changePhoto() async {
    context.unfocus();
    final cubit = context.read<DriverDetailsCubit>();
    if (cubit.state.photoStatus.isLoading) return;
    final picked = await getIt<BaseFilePickerService>().pickImage();
    if (picked == null || !mounted) return;
    await cubit.updatePhoto(picked.path);
  }

  void _onPhotoStatus(BuildContext context, DriverDetailsState state) {
    if (state.photoStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.photoStatus.isSuccess) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kProfilePhotoUpdated : message,
      );
    }
  }

  /// Save is enabled only when the name differs from the stored one.
  bool _hasChanges(DriverEntity? driver) =>
      _name.text.trim() != (driver?.fullName ?? '').trim();

  /// Email / phone are changed through their own dialog, so only the name
  /// is sent.
  void _save() {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<DriverDetailsCubit>().updateProfile(
      UpdateProfileParams(fullName: _name.text),
    );
  }

  void _onStatus(BuildContext context, DriverDetailsState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.successMessage ?? '';
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kProfileUpdated : message,
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.editing;
    return MultiBlocListener(
      listeners: [
        BlocListener<DriverDetailsCubit, DriverDetailsState>(
          listenWhen: (a, b) => a.driver != b.driver,
          listener: (_, state) =>
              editing ? _fillContact(state.driver) : _fill(state.driver),
        ),
        if (editing) ...[
          BlocListener<DriverDetailsCubit, DriverDetailsState>(
            listenWhen: (a, b) => a.apiStatus != b.apiStatus,
            listener: _onStatus,
          ),
          BlocListener<DriverDetailsCubit, DriverDetailsState>(
            listenWhen: (a, b) => a.photoStatus != b.photoStatus,
            listener: _onPhotoStatus,
          ),
        ],
      ],
      child: AppScaffold(
        key: editing
            ? SettingsWidgetKeys.editDriverDetailsPage
            : SettingsWidgetKeys.driverDetailsPage,
        appBar: AppAppBar(
          title: l10n.kDriverDetails,
          actions: [
            if (!editing)
              AppTextLink(
                key: SettingsWidgetKeys.driverDetailsEditButton,
                text: l10n.kEdit,
                onTap: _openEdit,
              ),
          ],
        ),
        scrollable: true,
        bottomAction: editing
            ? BlocBuilder<DriverDetailsCubit, DriverDetailsState>(
                buildWhen: (a, b) =>
                    a.apiStatus != b.apiStatus || a.driver != b.driver,
                builder: (_, state) => ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _name,
                  builder: (_, _, _) => AppButton.primary(
                    key: SettingsWidgetKeys.editDriverDetailsSaveButton,
                    label: l10n.kSaveChanges,
                    onPressed: _hasChanges(state.driver) ? _save : null,
                    isLoading: state.apiStatus.isLoading,
                  ),
                ),
              )
            : null,
        body: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSpacing.vGapLg,
              Center(
                child: BlocBuilder<DriverDetailsCubit, DriverDetailsState>(
                  buildWhen: (a, b) =>
                      a.driver?.profilePic != b.driver?.profilePic ||
                      a.photoStatus != b.photoStatus,
                  builder: (_, state) => AppAvatar(
                    key: SettingsWidgetKeys.driverDetailsPhotoImage,
                    imageUrl: state.driver?.profilePic,
                    size: AppSizes.avatarProfile,
                    onEdit: editing ? _changePhoto : null,
                  ).skeletonize(loading: state.photoStatus.isLoading),
                ),
              ),
              AppSpacing.vGapXl,
              FieldTitle(l10n.kFullName),
              NameField(
                key: SettingsWidgetKeys.driverDetailsNameField,
                controller: _name,
                focusNode: _nameFocus,
                enabled: editing,
                onFieldSubmitted: (_) {
                  final driver = context
                      .read<DriverDetailsCubit>()
                      .state
                      .driver;
                  if (_hasChanges(driver)) _save();
                },
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kEmailAddress),
              EmailField(
                key: SettingsWidgetKeys.driverDetailsEmailField,
                controller: _email,
                enabled: editing,
                readOnly: editing,
                suffix: editing
                    ? FieldSuffixLink(
                        key: SettingsWidgetKeys
                            .editDriverDetailsEmailChangeButton,
                        text: l10n.kChange,
                        onTap: () => _changeContact(OtpChannel.email),
                      )
                    : null,
              ),
              AppSpacing.vGapMd,
              FieldTitle(l10n.kPhoneNumber),
              PhoneField(
                key: SettingsWidgetKeys.driverDetailsPhoneField,
                country: _country,
                controller: _phone,
                enabled: editing,
                readOnly: editing,
                suffix: editing
                    ? FieldSuffixLink(
                        key: SettingsWidgetKeys
                            .editDriverDetailsPhoneChangeButton,
                        text: l10n.kChange,
                        onTap: () => _changeContact(OtpChannel.phone),
                      )
                    : null,
              ),
              AppSpacing.vGapLg,
            ],
          ),
        ),
      ),
    );
  }
}
