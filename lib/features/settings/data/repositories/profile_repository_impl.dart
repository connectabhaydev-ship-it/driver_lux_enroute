import 'package:dartz/dartz.dart';

import '../../../../core/network/network.dart';
import '../../../../core/services/services.dart';
import '../../../auth/data/models/driver_model.dart';
import '../../../auth/domain/repositories/auth_repository.dart';
import '../../domain/entities/profile_update_result.dart';
import '../../domain/entities/update_profile_param.dart';
import '../../domain/entities/update_vehicle_param.dart';
import '../../domain/repositories/profile_repository.dart';
import '../data_sources/remote/profile_remote_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  ProfileRepositoryImpl({
    required this._remote,
    required AuthRepository authRepository,
    required BaseFileUploadService fileUploadService,
  }) : _auth = authRepository,
       _fileUpload = fileUploadService;

  final ProfileRemoteDataSource _remote;
  final AuthRepository _auth;
  final BaseFileUploadService _fileUpload;

  /// Saves the profile and merges the response driver into the stored
  /// session driver. No profile fetch follows.
  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  ) => guardCall(() => _save(_remote.updateProfile(params)));

  /// Uploads the photo (S3), then sends only its URL in the profile `PUT`.
  @override
  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  ) => guardCall(() async {
    final url = await _fileUpload.uploadImage(filePath);
    return _save(_remote.updateProfile(UpdateProfileParams(profilePic: url)));
  });

  /// Uploads the newly picked images in parallel (S3), then sends their
  /// URLs with the changed fields in one `PUT`.
  @override
  Future<Either<Exception, ProfileUpdateResult>> updateVehicle(
    UpdateVehicleParams params,
  ) => guardCall(() async {
    final entries = params.documents.entries.toList();
    final urls = await Future.wait([
      for (final entry in entries) _fileUpload.uploadImage(entry.value),
    ]);
    return _save(
      _remote.updateVehicle(
        params.withDocuments({
          for (var i = 0; i < entries.length; i++) entries[i].key: urls[i],
        }),
      ),
    );
  });

  Future<ProfileUpdateResult> _save(
    Future<({DriverModel driver, String message})> request,
  ) async {
    final response = await request;
    final driver =
        await _auth.updateCurrentDriver(response.driver) ?? response.driver;
    return ProfileUpdateResult(driver: driver, message: response.message);
  }
}
