import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/widgets/widgets.dart';
import 'auth_logo.dart';

/// Shared layout of the auth form screens (design): back button, logo,
/// title + subtitle, then the screen's [children], scrollable.
///
/// The app bar only hosts the back button, so it is added only when the route
/// can pop and [showBack] is true; otherwise it would be an empty band that
/// clips scrolled content.
class AuthFormLayout extends StatelessWidget {
  const AuthFormLayout({
    required this.pageKey,
    required this.title,
    required this.children,
    this.subtitle,
    this.showBack = true,
    super.key,
  });

  final Key pageKey;
  final String title;
  final String? subtitle;
  final List<Widget> children;

  /// False hides the back button even when the route can pop (Sign Up).
  final bool showBack;

  PreferredSizeWidget? _appBar(BuildContext context) =>
      showBack && Navigator.of(context).canPop() ? const AppAppBar() : null;

  @override
  Widget build(BuildContext context) {
    final appBar = _appBar(context);
    return AppScaffold(
      key: pageKey,
      appBar: appBar,
      scrollable: true,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Same space the app bar takes, so the logo sits at the same height
          // on every auth screen; it scrolls away with the content.
          if (appBar == null) const SizedBox(height: AppSizes.appBarHeight),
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
}
