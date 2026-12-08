import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

/// App-wide [ThemeMode], persisted across launches. Defaults to the system mode.
/// Uses the **preferences** storage (survives logout), passed from DI.
class ThemeCubit extends HydratedCubit<ThemeMode> {
  ThemeCubit({super.storage}) : super(ThemeMode.system);

  void updateTheme(ThemeMode themeMode) => emit(themeMode);

  @override
  ThemeMode? fromJson(Map<String, dynamic> json) {
    final name = json['themeMode'] as String?;
    return ThemeMode.values.asNameMap()[name] ?? ThemeMode.system;
  }

  @override
  Map<String, dynamic>? toJson(ThemeMode state) => {'themeMode': state.name};
}
