import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/widgets/widgets.dart';
import 'auth_logo.dart';

/// Shared layout of the auth form screens (design): back button, logo,
/// title + subtitle, then the screen's [children], scrollable.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    required this.pageKey,
    required this.title,
    required this.children,
    this.subtitle,
    super.key,
  });

  final Key pageKey;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppScaffold(
    key: pageKey,
    appBar: const AppAppBar(),
    scrollable: true,
    body: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AuthLogo(),
        AppSpacing.vGapXl,
        AppScreenHeader(title: title, subtitle: subtitle),
        AppSpacing.vGapXl,
        ...children,
        AppSpacing.vGapLg,
      ],
    ),
  );
}
