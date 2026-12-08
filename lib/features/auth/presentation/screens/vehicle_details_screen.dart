import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/enums/enums.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../../core/validators/validators.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../injection_container.dart';
import '../args/vehicle_details_args.dart';
import '../bloc/vehicle_details/vehicle_details_bloc.dart';
import 'sign_up_completed_screen.dart';

/// Sign-up step 3 (design: Vehicle Details): vehicle type, make, plate and
/// one image card per [DriverDocument]. Continue uploads and registers.
class VehicleDetailsScreen extends StatefulWidget {
  const VehicleDetailsScreen({required this.args, super.key});

  static const String routeName = '/vehicle-details';

  final VehicleDetailsArgs args;

  @override
  State<VehicleDetailsScreen> createState() => _VehicleDetailsScreenState();
}

class _VehicleDetailsScreenState extends State<VehicleDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _make = TextEditingController();
  final _plate = TextEditingController();
  final _makeFocus = FocusNode();
  final _plateFocus = FocusNode();

  @override
  void dispose() {
    _make.dispose();
    _plate.dispose();
    _makeFocus.dispose();
    _plateFocus.dispose();
    super.dispose();
  }

  Future<void> _pickVehicleType(BuildContext context) async {
    final bloc = context.read<VehicleDetailsBloc>();
    final type = await AppOptionSheet.show<VehicleType>(
      context,
      title: context.l10n.kSelectVehicleType,
      selected: bloc.state.vehicleType,
      options: [
        for (final t in VehicleType.values)
          AppOption(
            value: t,
            label: t.label(context.l10n),
            key: AuthWidgetKeys.vehicleDetailsVehicleTypeOption(t),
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
    final picked = await getIt<BaseFilePickerService>().pickImage(
      crop: document == DriverDocument.profilePic
          ? const ImageCropOptions.avatar()
          : const ImageCropOptions(),
    );
    if (picked != null && !bloc.isClosed) {
      bloc.add(DocumentPicked(document: document, path: picked.path));
    }
  }

  void _submit(BuildContext context) {
    context.unfocus();
    final bloc = context.read<VehicleDetailsBloc>();
    if (!_formKey.currentState!.validate()) return;
    final missing = bloc.state.missingDocument;
    if (missing != null) {
      alertService.showErrorMessage(
        context.l10n.kDocumentRequired(missing.label(context.l10n)),
      );
      return;
    }
    bloc.add(
      VehicleDetailsSubmitted(
        account: widget.args.account,
        vehicleMakerType: _make.text,
        vehiclePlateNumber: _plate.text,
      ),
    );
  }

  void _onStatus(BuildContext context, VehicleDetailsState state) {
    if (state.apiStatus.isError) {
      alertService.showErrorMessage(state.errorMessage ?? '');
    }
    if (state.apiStatus.isSuccess) {
      final message = state.message ?? '';
      if (message.isNotEmpty) alertService.showSuccessMessage(message);
      context.go(SignUpCompletedScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider(
      create: (_) => getIt<VehicleDetailsBloc>(),
      child: BlocListener<VehicleDetailsBloc, VehicleDetailsState>(
        listenWhen: (a, b) => a.apiStatus != b.apiStatus,
        listener: _onStatus,
        child: Form(
          key: _formKey,
          child: AppScaffold(
            key: AuthWidgetKeys.vehicleDetailsPage,
            appBar: AppAppBar(title: l10n.kVehicleDetails),
            scrollable: true,
            body: BlocBuilder<VehicleDetailsBloc, VehicleDetailsState>(
              builder: (context, state) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FieldTitle(l10n.kVehicleType),
                  AppSelectField(
                    key: AuthWidgetKeys.vehicleDetailsVehicleTypeField,
                    value: state.vehicleType?.label(l10n),
                    hintText: l10n.kSelectVehicleType,
                    validator: AppValidators.required,
                    onTap: () => _pickVehicleType(context),
                  ),
                  AppSpacing.vGapMd,
                  FieldTitle(l10n.kVehicleMake),
                  CustomFormField(
                    key: AuthWidgetKeys.vehicleDetailsVehicleMakeField,
                    controller: _make,
                    focusNode: _makeFocus,
                    nextFocusNode: _plateFocus,
                    hintText: l10n.kVehicleMakeHint,
                    textCapitalization: TextCapitalization.words,
                    validator: AppValidators.required,
                  ),
                  AppSpacing.vGapMd,
                  for (final document in DriverDocument.values) ...[
                    FieldTitle(document.label(l10n)),
                    AppImageUploadTile(
                      key: AuthWidgetKeys.vehicleDetailsDocumentTile(document),
                      semanticLabel: document.label(l10n),
                      imagePath: state.documents[document],
                      onTap: state.apiStatus.isLoading
                          ? null
                          : () => _pickDocument(context, document),
                    ),
                    AppSpacing.vGapMd,
                  ],
                  FieldTitle(l10n.kVehiclePlateNumber),
                  CustomFormField(
                    key: AuthWidgetKeys.vehicleDetailsPlateNumberField,
                    controller: _plate,
                    focusNode: _plateFocus,
                    hintText: l10n.kVehiclePlateNumberHint,
                    textCapitalization: TextCapitalization.characters,
                    textInputAction: TextInputAction.done,
                    validator: AppValidators.required,
                    onFieldSubmitted: (_) => _submit(context),
                  ),
                  AppSpacing.vGapXl,
                  AppButton.primary(
                    key: AuthWidgetKeys.vehicleDetailsContinueButton,
                    label: l10n.kContinue,
                    isLoading: state.apiStatus.isLoading,
                    onPressed: () => _submit(context),
                  ),
                  AppSpacing.vGapLg,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
