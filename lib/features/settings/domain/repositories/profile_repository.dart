import 'package:dartz/dartz.dart';

import '../entities/profile_update_result.dart';
import '../entities/update_profile_param.dart';
import '../entities/update_vehicle_param.dart';

abstract class ProfileRepository {
  /// Saves [params] and merges the result into the session driver.
  Future<Either<Exception, ProfileUpdateResult>> updateProfile(
    UpdateProfileParams params,
  );

  /// Uploads the image at [filePath], then saves its URL as the profile
  /// photo (merged into the session driver like [updateProfile]).
  Future<Either<Exception, ProfileUpdateResult>> updateProfilePhoto(
    String filePath,
  );

  /// Uploads the newly picked images, then saves the changed vehicle
  /// fields (merged into the session driver like [updateProfile]).
  Future<Either<Exception, ProfileUpdateResult>> updateVehicle(
    UpdateVehicleParams params,
  );
}
