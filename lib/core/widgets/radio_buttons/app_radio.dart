import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';

/// The app's radio (design: Ride Summary payment cards): a circle — gray
/// outline when off; black outline with a filled dot when on. Display only:
/// the row it sits in handles the tap and the semantics.
class AppRadio extends StatelessWidget {
  const AppRadio({required this.selected, super.key});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AnimatedContainer(
      duration: AppMotion.fast,
      width: AppSizes.checkbox,
      height: AppSizes.checkbox,
      padding: const EdgeInsets.all(AppSpacing.xxs),
      decoration: BoxDecoration(
        color: colors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? colors.primary : colors.outline,
          width: AppSizes.borderThin,
        ),
      ),
      child: AnimatedOpacity(
        duration: AppMotion.fast,
        opacity: selected ? 1 : 0,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
