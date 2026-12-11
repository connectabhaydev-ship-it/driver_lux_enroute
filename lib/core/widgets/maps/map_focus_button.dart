import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../buttons/app_circle_button.dart';
import '../universal_image.dart';

/// Round button over a map that centres it on the user's position.
/// [AppMap] shows it when given `onFocus`. [MapFocusButton.recenter] fits the
/// map's content instead.
class MapFocusButton extends StatelessWidget {
  /// Carries [CommonWidgetKeys.mapFocusButton] unless a `key` is passed.
  const MapFocusButton({required this.onTap, Key? key})
    : _recenter = false,
      super(key: key ?? CommonWidgetKeys.mapFocusButton);

  /// Brings the whole trip (route, pins, car) back into view, e.g. after the
  /// user panned away. Same default key: a screen shows one of the two.
  const MapFocusButton.recenter({required this.onTap, Key? key})
    : _recenter = true,
      super(key: key ?? CommonWidgetKeys.mapFocusButton);

  final VoidCallback onTap;
  final bool _recenter;

  @override
  Widget build(BuildContext context) {
    return AppCircleButton(
      // TODO(icon): my-location icon; the location pin stands in until it's
      // provided.
      icon: UniversalImage(
        path: _recenter
            ? Assets.svgs.mapCameraRefit.path
            : Assets.svgs.locationPin.path,
      ),
      semanticLabel: _recenter
          ? context.l10n.kRecenterMap
          : context.l10n.kMyLocation,
      onTap: onTap,
    );
  }
}
