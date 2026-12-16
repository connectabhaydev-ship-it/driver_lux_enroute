import 'package:meta/meta.dart';

import '../../generated/assets.gen.dart';

/// Large images and SVGs precached at app start (`bootstrap.dart`), so they
/// show on first frame without a pop-in. Rule: "Precache large images and
/// SVGs" in `docs/project/rules.md`.
@immutable
abstract final class PrecacheAssets {
  const PrecacheAssets._();

  static final List<String> paths = [
    // TODO(welcome): restore when Welcome is shown again (skipped for now,
    // see AuthRoutes.signedOutHome).
    // Assets.images.welcomeScreenBg.path,
    // Assets.svgs.email.path,
    // Assets.svgs.apple.path,
    // Assets.svgs.google.path,
    // Dashboard bottom nav
    Assets.images.luxLogo.path,
    // Default avatar + edit badge (settings, sign up, driver details)
    Assets.svgs.defaultAvatar.path,
    Assets.svgs.editAvatar.path,
    // Earnings tab banner artwork
    Assets.images.earningsBanner.path,
    Assets.images.accountLoggedOut.path,
    // Empty ride lists (Ongoing Rides, Upcoming, History)
    Assets.images.noHistory.path,
  ];
}
