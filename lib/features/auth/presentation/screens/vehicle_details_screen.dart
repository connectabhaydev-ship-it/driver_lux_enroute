import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/constants.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/utils/utils.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../args/vehicle_details_args.dart';
import '../bloc/vehicle_details/vehicle_details_bloc.dart';
import 'sign_up_completed_screen.dart';

/// Sign-up step 3 (design: Vehicle Details): every `POST /api/driver`
/// vehicle field, grouped: vehicle (type, make, name, plate, photo), then
/// registration, insurance, driver documents, inspection, airport permit. Vehicle type comes from `GET /api/vehicle`; only make,
/// plate and the required documents must be filled. Continue uploads and
/// registers. Opened from Settings ([VehicleDetailsArgs.edit]) it shows the
/// driver's stored details, and Save Changes uploads new images and sends
/// only the changed fields (`PUT /api/driver`).
class VehicleDetailsScreen extends StatefulWidget {
  const VehicleDetailsScreen({required this.args, super.key});

  static const String routeName = '/vehicle-details';

  /// Settings → Vehicle Details, nested under the Settings tab.
  static const String settingsPath = 'vehicle-details';
  static const String settingsRouteName = '/settings/$settingsPath';

  final VehicleDetailsArgs args;

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _make = TextEditingController();
  final _name = TextEditingController();
  final _registration = TextEditingController();
  final _plate = TextEditingController();
  final _makeFocus = FocusNode();
  final _nameFocus = FocusNode();
  final _registrationFocus = FocusNode();
  final _plateFocus = FocusNode();

  /// Continue / Save was tapped: the required image cards show their errors
  /// inline from now on, with the fields' own errors.
  final _showErrors = ValueNotifier<bool>(false);

  /// Finds a card, to scroll to its error.
  final _documentKeys = {
    for (final document in DriverDocument.values) document: GlobalKey(),
  };

  /// Field rules for the country of the dial code picked on Sign up.
  late final _rules = VehicleValidators.forDialCode(widget.args.dialCode);

  @override
  void initState() {
    super.initState();
    final vehicle = widget.args.driver?.vehicle;
    if (vehicle != null) {
      _make.text = vehicle.makerType ?? '';
      _name.text = vehicle.name ?? '';
      _registration.text = vehicle.registrationNumber ?? '';
      _plate.text = vehicle.plateNumber ?? '';
    }
  }

  @override
  void dispose() {
    _make.dispose();
    _name.dispose();
    _registration.dispose();
    _plate.dispose();
    _makeFocus.dispose();
    _nameFocus.dispose();
    _registrationFocus.dispose();
    _plateFocus.dispose();
    _showErrors.dispose();
    super.dispose();
  }

  /// Lists every [VehicleType].
  Future<void> _pickVehicleType(BuildContext context) async {
    final bloc = context.read<VehicleDetailsBloc>();
    final l10n = context.l10n;
    context.unfocus();
    final type = await AppOptionSheet.show<VehicleType>(
      context,
      title: l10n.kSelectVehicleType,
      selected: bloc.state.vehicleType,
      options: [
        for (final type in VehicleType.values)
          AppOption(
            value: type,
            label: type.label(l10n),
            key: AuthWidgetKeys.vehicleDetailsVehicleTypeOption(type),
          ),
      ],
    );
    if (type != null && !bloc.isClosed) bloc.add(VehicleTypeSelected(type));
  }

  Future<void> _pickDocument(
    BuildContext context,
    DriverDocument document,
  ) async {
    final bloc = context.read<VehicleDetailsBloc>();
    context.unfocus();
    final picked = await getIt<BaseFilePickerService>().pickImage();
    if (picked != null && !bloc.isClosed) {
      bloc.add(DocumentPicked(document: document, path: picked.path));
    }
  }

  /// Expiry dates run from today up to [AppConstants.documentExpiryMaxYears].
  Future<void> _pickExpiry(
    BuildContext context,
    DriverDocument document,
  ) async {
    final bloc = context.read<VehicleDetailsBloc>();
    context.unfocus();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: bloc.state.expiries[document] ?? today,
      firstDate: today,
      lastDate: DateTime(
        today.year + AppConstants.documentExpiryMaxYears,
        today.month,
        today.day,
      ),
    );
    if (picked != null && !bloc.isClosed) {
      bloc.add(ExpiryPicked(document: document, date: picked));
    }
  }

  /// Centres the first item with an error, which may be scrolled out of view.
  void _reveal(BuildContext target) {
    // Not awaited: a scroll the user interrupts needs no follow-up.
    unawaited(
      Scrollable.ensureVisible(
        target,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppMotion.normal,
        curve: AppMotion.standard,
      ),
    );
  }

  void _submit(BuildContext context) {
    context.unfocus();
    final bloc = context.read<VehicleDetailsBloc>();
    final l10n = context.l10n;
    // Everything is checked in one pass, so all errors show at once, each
    // under its own field or card.
    _showErrors.value = true;
    final invalidField = _formKey.currentState!
        .validateGranularly()
        .firstOrNull;
    final missing = bloc.state.missingDocument;
    if (invalidField != null || missing != null) {
      // Every text field sits above the first required card.
      final target =
          invalidField?.context ?? _documentKeys[missing]?.currentContext;
      if (target != null) {
        _reveal(target);
      } else if (missing != null) {
        // Not on this page (the profile photo): no card to show it under.
        alertService.showErrorMessage(
          l10n.kDocumentRequired(missing.label(l10n)),
        );
      }
      return;
    }
    final account = widget.args.account;
    if (account == null) {
      final changes = bloc.changes(
        vehicleMakerType: _make.text,
        vehiclePlateNumber: _plate.text,
        vehicleName: _name.text,
        registrationNumber: _registration.text,
      );
      // Nothing edited: nothing to send.
      changes.isEmpty
          ? context.pop()
          : bloc.add(VehicleDetailsUpdated(changes));
      return;
    }
    bloc.add(
      VehicleDetailsSubmitted(
        account: account,
        vehicleMakerType: _make.text,
        vehiclePlateNumber: _plate.text,
        vehicleName: _name.text,
        registrationNumber: _registration.text,
      ),
    );
  }

  void _onStatus(BuildContext context, VehicleDetailsState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (!state.apiStatus.isSuccess) return;
    final message = state.message ?? '';
    if (widget.args.isEditing) {
      alertService.showSuccessMessage(
        message.isEmpty ? context.l10n.kVehicleDetailsUpdated : message,
      );
      context.pop();
      return;
    }
    if (message.isNotEmpty) alertService.showSuccessMessage(message);
    context.go(SignUpCompletedScreen.routeName);
  }

  /// One image card, plus its expiry date field when it has one, each
  /// followed by the standard field gap (add none after it). Rebuilds
  /// only when this document's image, expiry or the submit state changes.
  Widget _document(DriverDocument document) =>
      BlocBuilder<VehicleDetailsBloc, VehicleDetailsState>(
        buildWhen: (a, b) =>
            a.documents[document] != b.documents[document] ||
            a.documentUrls[document] != b.documentUrls[document] ||
            a.expiries[document] != b.expiries[document] ||
            a.apiStatus.isLoading != b.apiStatus.isLoading,
        builder: (context, state) {
          final l10n = context.l10n;
          final expiry = state.expiries[document];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            key: _documentKeys[document],
            children: [
              FieldTitle(document.label(l10n)),
              AppImageUploadTile(
                key: AuthWidgetKeys.vehicleDetailsDocumentTile(document),
                semanticLabel: document.label(l10n),
                imagePath: state.documents[document],
                imageUrl: state.documentUrls[document],
                onTap: state.apiStatus.isLoading
                    ? null
                    : () => _pickDocument(context, document),
                onDelete: () => context.read<VehicleDetailsBloc>().add(
                  DocumentRemoved(document),
                ),
                deleteKey: AuthWidgetKeys.vehicleDetailsDocumentDeleteButton(
                  document,
                ),
              ),
              InlineError(
                textKey: AuthWidgetKeys.vehicleDetailsDocumentErrorText(
                  document,
                ),
                listenable: _showErrors,
                visible: () => _showErrors.value && state.isMissing(document),
                message: l10n.kDocumentRequired(document.label(l10n)),
              ),
              AppSpacing.vGapMd,
              if (document.expiryApiKey != null) ...[
                FieldTitle(document.expiryLabel(l10n)),
                AppSelectField(
                  key: AuthWidgetKeys.vehicleDetailsExpiryField(document),
                  value: expiry == null
                      ? null
                      : DateTimeUtils.format(
                          expiry,
                          AppConstants.driverDocumentDatePattern,
                        ),
                  hintText: l10n.kSelectExpiryDate,
                  onTap: () => _pickExpiry(context, document),
                ),
                AppSpacing.vGapMd,
              ],
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) {
        final bloc = getIt<VehicleDetailsBloc>();
        final driver = widget.args.driver;
        final account = widget.args.account;
        if (driver != null) bloc.add(VehicleDetailsPrefilled(driver));
        if (account != null) {
          bloc.add(
            DocumentPicked(
              document: DriverDocument.profilePic,
              path: account.profilePicPath,
            ),
          );
        }
        return bloc;
      },
      child: MultiBlocListener(
        listeners: [
          BlocListener<VehicleDetailsBloc, VehicleDetailsState>(
            listenWhen: (a, b) => a.apiStatus != b.apiStatus,
            listener: _onStatus,
          ),
        ],
        child: Form(
          key: _formKey,
          child: AppScaffold(
            key: AuthWidgetKeys.vehicleDetailsPage,
            appBar: AppAppBar(title: l10n.kVehicleDetails),
            scrollable: true,
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FieldTitle(l10n.kVehicleType),
                BlocBuilder<VehicleDetailsBloc, VehicleDetailsState>(
                  buildWhen: (a, b) => a.vehicleType != b.vehicleType,
                  builder: (context, state) => AppSelectField(
                    key: AuthWidgetKeys.vehicleDetailsVehicleTypeField,
                    value: state.vehicleType?.label(l10n),
                    hintText: l10n.kSelectVehicleType,
                    onTap: () => _pickVehicleType(context),
                  ),
                ),
                AppSpacing.vGapMd,
                FieldTitle(l10n.kVehicleMake),
                CustomFormField(
                  key: AuthWidgetKeys.vehicleDetailsVehicleMakeField,
                  controller: _make,
                  focusNode: _makeFocus,
                  nextFocusNode: _nameFocus,
                  hintText: l10n.kVehicleMakeHint,
                  textCapitalization: TextCapitalization.words,
                  validator: _rules.make,
                ),
                AppSpacing.vGapMd,
                FieldTitle(l10n.kVehicleName),
                CustomFormField(
                  key: AuthWidgetKeys.vehicleDetailsVehicleNameField,
                  controller: _name,
                  focusNode: _nameFocus,
                  nextFocusNode: _plateFocus,
                  hintText: l10n.kVehicleNameHint,
                  textCapitalization: TextCapitalization.words,
                  validator: _rules.model,
                ),
                AppSpacing.vGapMd,
                FieldTitle(l10n.kVehiclePlateNumber),
                CustomFormField(
                  key: AuthWidgetKeys.vehicleDetailsPlateNumberField,
                  controller: _plate,
                  focusNode: _plateFocus,
                  hintText: l10n.kVehiclePlateNumberHint,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  validator: _rules.plateNumber,
                ),
                AppSpacing.vGapMd,
                // Cards in DriverDocument order: vehicle photo,
                // registration (number, card, expiry), insurance, driver
                // documents, inspection.
                for (final document in DriverDocument.values.where(
                  (d) => !d.isPickedOnSignUp && !d.isAirportPermit,
                )) ...[
                  if (document == DriverDocument.vehicleRegistrationImage) ...[
                    FieldTitle(l10n.kVehicleRegistrationNumber),
                    CustomFormField(
                      key: AuthWidgetKeys.vehicleDetailsRegistrationNumberField,
                      controller: _registration,
                      focusNode: _registrationFocus,
                      hintText: l10n.kVehicleRegistrationNumberHint,
                      textCapitalization: TextCapitalization.characters,
                      textInputAction: TextInputAction.done,
                      validator: _rules.registrationNumber,
                    ),
                    AppSpacing.vGapMd,
                  ],
                  _document(document),
                ],
                BlocBuilder<VehicleDetailsBloc, VehicleDetailsState>(
                  buildWhen: (a, b) => a.hasAirportPermit != b.hasAirportPermit,
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppCheckbox(
                        key: AuthWidgetKeys.vehicleDetailsAirportPermitCheckbox,
                        value: state.hasAirportPermit,
                        label: l10n.kHasAirportPermit,
                        onChanged: (value) => context
                            .read<VehicleDetailsBloc>()
                            .add(AirportPermitToggled(value)),
                      ),
                      AppSpacing.vGapMd,
                      if (state.hasAirportPermit)
                        _document(DriverDocument.airportImage),
                    ],
                  ),
                ),
                BlocBuilder<VehicleDetailsBloc, VehicleDetailsState>(
                  buildWhen: (a, b) => a.apiStatus != b.apiStatus,
                  builder: (context, state) => AppButton.primary(
                    key: widget.args.isEditing
                        ? AuthWidgetKeys.vehicleDetailsSaveButton
                        : AuthWidgetKeys.vehicleDetailsContinueButton,
                    label: widget.args.isEditing
                        ? l10n.kSaveChanges
                        : l10n.kContinue,
                    isLoading: state.apiStatus.isLoading,
                    onPressed: () => _submit(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
