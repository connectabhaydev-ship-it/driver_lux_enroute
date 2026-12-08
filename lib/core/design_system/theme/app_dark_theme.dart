import 'package:material_ui/material_ui.dart';

/// Not designed yet: the stylesheet defines a light palette only.
///
/// Until a dark palette exists, `App` passes no `darkTheme`, so Flutter uses
/// [AppLightTheme] in dark mode too. To add dark mode: define the dark
/// palette in `AppColors`, build a `ColorScheme` here like `AppLightTheme`
/// (component themes already take a `ColorScheme`), then pass `darkTheme:`
/// in `app.dart`.
@immutable
abstract final class AppDarkTheme {
  const AppDarkTheme._();

  static ThemeData? get theme => null;
}
