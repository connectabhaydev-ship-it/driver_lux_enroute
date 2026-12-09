import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../pressable_container.dart';
import '../universal_image.dart';

/// A row of [max] stars, the first [value] filled. With [onChanged] each
/// star is tappable and reports its number (1–[max]); without it the bar
/// only shows a rating.
class AppRatingBar extends StatelessWidget {
  const AppRatingBar({
    required this.value,
    this.onChanged,
    this.max = AppConstants.ratingMaxStars,
    this.size = AppSizes.ratingStar,
    super.key,
  });

  final int value;
  final ValueChanged<int>? onChanged;
  final int max;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var star = 1; star <= max; star++)
          Padding(
            padding: AppSpacing.hXs,
            child: PressableContainer(
              key: CommonWidgetKeys.ratingStar(star),
              onTap: switch (onChanged) {
                final changed? => () => changed(star),
                null => null,
              },
              tooltip: l10n.kRateStars(star),
              child: _Star(filled: star <= value, size: size),
            ),
          ),
      ],
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.filled, required this.size});

  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    // One star asset, tinted: accent when filled, muted when empty.
    return UniversalImage(
      path: Assets.svgs.star.path,
      width: size,
      height: size,
      color: filled ? colors.tertiary : colors.outlineVariant,
    );
  }
}
