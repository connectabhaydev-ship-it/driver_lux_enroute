import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../../../auth/domain/entities/driver_entity.dart';
import '../bloc/settings/settings_cubit.dart';
import '../widgets/driver_photo.dart';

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
    create: (_) => getIt<SettingsCubit>(),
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
    final driver = context.read<SettingsCubit>().state;
    final phone = CountryPhones.split(driver?.mobile);
    _country = ValueNotifier(phone.country);
    _fill(driver);
  }

  /// Shows [driver]'s values in the fields.
  void _fill(DriverEntity? driver) {
    _name.text = driver?.fullName ?? '';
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

  void _save() {
    context.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    // TODO(driver-details): save through `PUT /api/driver`.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final editing = widget.editing;
    return AppScaffold(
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
              onTap: () => context.push(DriverDetailsScreen.editRouteName),
            ),
        ],
      ),
      scrollable: true,
      bottomAction: editing
          ? AppButton.primary(
              key: SettingsWidgetKeys.editDriverDetailsSaveButton,
              label: l10n.kSaveChanges,
              onPressed: _save,
            )
          : null,
      body: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.vGapLg,
            Center(
              child: DriverPhoto(
                key: SettingsWidgetKeys.driverDetailsPhotoImage,
                url: context.select<SettingsCubit, String?>(
                  (cubit) => cubit.state?.profilePic,
                ),
                size: AppSizes.avatarXl,
                borderRadius: AppRadius.driverPhotoLg,
                iconSize: AppSizes.iconXl,
              ),
            ),
            AppSpacing.vGapXl,
            FieldTitle(l10n.kFullName),
            NameField(
              key: SettingsWidgetKeys.driverDetailsNameField,
              controller: _name,
              focusNode: _nameFocus,
              enabled: editing,
              onFieldSubmitted: (_) => _save(),
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kEmailAddress),
            EmailField(
              key: SettingsWidgetKeys.driverDetailsEmailField,
              controller: _email,
              enabled: editing,
              readOnly: editing,
            ),
            AppSpacing.vGapMd,
            FieldTitle(l10n.kPhoneNumber),
            PhoneField(
              key: SettingsWidgetKeys.driverDetailsPhoneField,
              country: _country,
              controller: _phone,
              enabled: editing,
              readOnly: editing,
            ),
            AppSpacing.vGapLg,
          ],
        ),
      ),
    );
  }
}
