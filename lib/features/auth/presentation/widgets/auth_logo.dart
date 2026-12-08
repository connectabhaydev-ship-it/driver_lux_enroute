import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Lux Enroute logo at the top of auth screens (provided `auth_form_logo.png`).
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: UniversalImage(
      path: Assets.images.authFormLogo.path,
      height: AppSizes.authLogo,
    ),
  );
}
