import '../../injection_container.dart';
import 'presentation/bloc/delete_account/delete_account_cubit.dart';
import 'presentation/bloc/settings/settings_cubit.dart';

/// Settings feature: blocs are factories (one per screen).
void injectSettings() {
  getIt
    ..registerFactory(() => SettingsCubit(authUseCase: getIt()))
    ..registerFactory(() => DeleteAccountCubit(authUseCase: getIt()));
}
