import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:meta/meta.dart';

import '../../../../../core/constants/constants.dart';
import '../../../../../core/enums/enums.dart';
import '../../../../../core/network/network.dart';
import '../../../../../core/utils/utils.dart';
import '../../../../settings/domain/entities/update_vehicle_param.dart';
import '../../../../settings/domain/use_cases/profile_use_case.dart';
import '../../../domain/entities/driver_entity.dart';
import '../../../domain/entities/register_driver_param.dart';
import '../../../domain/entities/sign_up_param.dart';
import '../../../domain/use_cases/auth_use_case.dart';

part 'vehicle_details_event.dart';
part 'vehicle_details_state.dart';

/// Sign-up step 3: vehicle type (the [VehicleType] values), picked document
/// images, expiry dates and the airport permit; Continue uploads the images
/// and registers the driver. From Settings ([VehicleDetailsPrefilled]) Save
/// uploads the new images and sends only the changed fields
/// (`PUT /api/driver`).
// cache: off — sign-up form with credentials and local files, never persisted
class VehicleDetailsBloc
    extends Bloc<VehicleDetailsEvent, VehicleDetailsState> {
  VehicleDetailsBloc({
    required this._authUseCase,
    required this._profileUseCase,
  }) : super(const VehicleDetailsState()) {
    on<VehicleDetailsPrefilled>(_onPrefilled);
    on<VehicleTypeSelected>(
      (event, emit) => emit(state.copyWith(vehicleType: event.type)),
    );
    on<DocumentPicked>(
      (event, emit) => emit(
        state.copyWith(
          documents: {...state.documents, event.document: event.path},
        ),
      ),
    );
    on<DocumentRemoved>(
      (event, emit) => emit(
        state.copyWith(
          documents: {...state.documents}..remove(event.document),
          documentUrls: {...state.documentUrls}..remove(event.document),
        ),
      ),
    );
    on<ExpiryPicked>(
      (event, emit) => emit(
        state.copyWith(
          expiries: {...state.expiries, event.document: event.date},
        ),
      ),
    );
    on<AirportPermitToggled>(
      (event, emit) => emit(state.copyWith(hasAirportPermit: event.value)),
    );
    on<VehicleDetailsSubmitted>(_onSubmitted);
    on<VehicleDetailsUpdated>(_onUpdated);
  }

  final AuthUseCase _authUseCase;
  final ProfileUseCase _profileUseCase;

  /// The stored driver being edited (Settings); null on sign-up.
  DriverEntity? _driver;

  /// The edits against the stored driver: only changed fields, newly
  /// picked images, removed stored images and changed expiry dates. Empty
  /// on sign-up.
  UpdateVehicleParams changes({
    required String vehicleMakerType,
    required String vehiclePlateNumber,
    required String vehicleName,
    required String registrationNumber,
  }) {
    final driver = _driver;
    if (driver == null) return const UpdateVehicleParams();
    final stored = driver.vehicle;
    String? changed(String value, String? old) {
      final text = value.trim();
      return text == (old ?? '').trim() ? null : text;
    }

    final storedExpiries = {
      DriverDocument.drivingLicense: stored.drivingLicenseExpiry,
      DriverDocument.vehicleRegistrationImage: stored.registrationExpiry,
      DriverDocument.insuranceImage: stored.insuranceExpiry,
    };
    final type = state.vehicleType;
    return UpdateVehicleParams(
      vehicleType: type != null && type != stored.type ? type : null,
      vehicleMakerType: changed(vehicleMakerType, stored.makerType),
      vehiclePlateNumber: changed(vehiclePlateNumber, stored.plateNumber),
      vehicleName: changed(vehicleName, stored.name),
      registrationNumber: changed(
        registrationNumber,
        stored.registrationNumber,
      ),
      documents: state.sentDocuments,
      removedDocuments: {
        for (final document in driver.documents.keys)
          if (!document.isPickedOnSignUp &&
              !state.documents.containsKey(document) &&
              !state.documentUrls.containsKey(document))
            document,
      },
      expiries: {
        for (final MapEntry(:key, :value) in state.expiries.entries)
          if (DateTimeUtils.format(
                value,
                AppConstants.driverDocumentDatePattern,
              ) !=
              storedExpiries[key])
            key: value,
      },
      hasAirportPermit: state.hasAirportPermit == stored.hasAirportPermit
          ? null
          : state.hasAirportPermit,
    );
  }

  void _onPrefilled(
    VehicleDetailsPrefilled event,
    Emitter<VehicleDetailsState> emit,
  ) {
    _driver = event.driver;
    final vehicle = event.driver.vehicle;
    final expiries = {
      DriverDocument.drivingLicense: vehicle.drivingLicenseExpiry,
      DriverDocument.vehicleRegistrationImage: vehicle.registrationExpiry,
      DriverDocument.insuranceImage: vehicle.insuranceExpiry,
    };
    emit(
      state.copyWith(
        vehicleType: vehicle.type,
        documentUrls: event.driver.documents,
        hasAirportPermit: vehicle.hasAirportPermit,
        expiries: {
          for (final MapEntry(:key, :value) in expiries.entries)
            key: ?DateTimeUtils.tryParsePattern(
              value,
              AppConstants.driverDocumentDatePattern,
            ),
        },
      ),
    );
  }

  Future<void> _onSubmitted(
    VehicleDetailsSubmitted event,
    Emitter<VehicleDetailsState> emit,
  ) async {
    // The screen validates first; this only guards against a stray submit.
    if (state.missingDocument != null) return;
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearMessage: true,
      ),
    );
    final result = await _authUseCase.registerDriver(
      RegisterDriverParams(
        account: event.account,
        vehicleType: state.vehicleType,
        vehicleMakerType: event.vehicleMakerType,
        vehiclePlateNumber: event.vehiclePlateNumber,
        vehicleName: event.vehicleName,
        registrationNumber: event.registrationNumber,
        documents: state.sentDocuments,
        expiries: state.expiries,
        hasAirportPermit: state.hasAirportPermit,
      ),
    );
    result.fold(
      (e) => e is RequestCancelledException
          ? emit(state.copyWith(apiStatus: ApiStatus.initial))
          : emit(
              state.copyWith(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
            ),
      (message) =>
          emit(state.copyWith(apiStatus: ApiStatus.success, message: message)),
    );
  }

  Future<void> _onUpdated(
    VehicleDetailsUpdated event,
    Emitter<VehicleDetailsState> emit,
  ) async {
    if (state.apiStatus.isLoading || event.params.isEmpty) return;
    emit(
      state.copyWith(
        apiStatus: ApiStatus.loading,
        clearError: true,
        clearMessage: true,
      ),
    );
    final result = await _profileUseCase.updateVehicle(event.params);
    result.fold(
      (e) => e is RequestCancelledException
          ? emit(state.copyWith(apiStatus: ApiStatus.initial))
          : emit(
              state.copyWith(
                apiStatus: ApiStatus.error,
                errorMessage: e.toString(),
              ),
            ),
      (saved) {
        _driver = saved.driver;
        emit(
          state.copyWith(apiStatus: ApiStatus.success, message: saved.message),
        );
      },
    );
  }
}
