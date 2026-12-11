import 'package:material_ui/material_ui.dart';

import '../../generated/assets.gen.dart';
import '../extensions/context_extensions.dart';
import 'universal_image.dart';

/// A vehicle's photo from [url], or the car placeholder when there is none
/// (or it fails to load). Used by vehicle cards and trip rows.
class VehicleImage extends StatelessWidget {
  const VehicleImage(this.url, {super.key, this.fit = BoxFit.contain});

  final String? url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final placeholder = UniversalImage(
      path: Assets.svgs.carPlaceholder.path,
      fit: fit,
      color: context.colors.outline,
    );
    final src = url;
    return src == null || src.isEmpty
        ? placeholder
        : UniversalImage.network(src, fit: fit, errorWidget: placeholder);
  }
}
