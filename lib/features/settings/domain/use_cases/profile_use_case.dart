import 'package:dartz/dartz.dart';

import '../entities/profile_update_result.dart';
import '../entities/update_profile_param.dart';
import '../entities/update_vehicle_param.dart';
import '../repositories/profile_repository.dart';

class ProfileUseCase {
  ProfileUseCase(this._repository);

  final ProfileRepository _repository;

  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  ) => _repository.updateProfile(params);

  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  ) => _repository.updateProfilePhoto(filePath);

  Future<Either<Exception, ProfileUpdateResult>> updateVehicle(
    UpdateVehicleParams params,
  ) => _repository.updateVehicle(params);
}
