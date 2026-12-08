import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../extensions/context_extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../buttons/app_circle_button.dart';
import '../universal_image.dart';

/// Round button over a map that centres it on the user's position.
/// [AppMap] shows it when given `onFocus`.
class MapFocusButton extends StatelessWidget {
  /// Carries [CommonWidgetKeys.mapFocusButton] unless a `key` is passed.
  const MapFocusButton({required this.onTap, Key? key})
    : super(key: key ?? CommonWidgetKeys.mapFocusButton);

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCircleButton(
      // TODO(icon): my-location / focus icon; the location pin stands in
      // until it's provided.
      icon: UniversalImage(path: Assets.svgs.locationPin.path),
      semanticLabel: context.l10n.kMyLocation,
      onTap: onTap,
    );
  }
}
