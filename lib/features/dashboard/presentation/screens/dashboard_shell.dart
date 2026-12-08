import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/widget_keys/widget_keys.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../../generated/assets.gen.dart';

/// Signed-in shell: hosts the tab pages ([navigationShell], kept alive by
/// `StatefulShellRoute.indexedStack`) above the floating [AppBottomNavBar].
class DashboardShell extends StatelessWidget {
  const DashboardShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  void _onTap(int index) => navigationShell.goBranch(
    index,
    // Tapping the open tab again returns it to its first page.
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      key: DashboardWidgetKeys.page,
      padded: false,
      // Tabs own their top inset.
      safeTop: false,
      // Tab content scrolls under the frosted nav bar; each tab's scroll
      // view pads by `context.bottomInset`.
      safeBottom: false,
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: AppBottomNavBar(
        leading: UniversalImage(
          path: Assets.images.luxLogo.path,
          height: AppSizes.navLogoHeight,
        ),
        currentIndex: navigationShell.currentIndex,
        onTap: _onTap,
        // Order matches the branches in DashboardRoutes.
        items: [
          AppNavItem(
            icon: Assets.svgs.bookRide,
            label: l10n.kUpcomingRides,
            id: 'rides',
          ),
          AppNavItem(
            icon: Assets.svgs.earnings,
            label: l10n.kEarnings,
            id: 'earnings',
          ),
          AppNavItem(
            icon: Assets.svgs.clock,
            label: l10n.kHistory,
            id: 'history',
          ),
          AppNavItem(
            icon: Assets.svgs.settings,
            label: l10n.kSettings,
            id: 'settings',
          ),
        ],
      ),
    );
  }
}
