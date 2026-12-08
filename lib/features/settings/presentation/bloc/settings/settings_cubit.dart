import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../auth/domain/entities/driver_entity.dart';
import '../../../../auth/domain/use_cases/auth_use_case.dart';

/// The signed-in driver shown in the Settings header, read from the stored
/// session (no API call).
// cache: off — reads the session, which is already stored locally
class SettingsCubit extends Cubit<DriverEntity?> {
  SettingsCubit({required AuthUseCase authUseCase})
    : super(authUseCase.currentDriver);
}
