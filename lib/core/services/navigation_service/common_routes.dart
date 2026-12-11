import 'package:go_router/go_router.dart';
import 'package:meta/meta.dart';

import '../../widgets/image_viewer/image_viewer.dart';
import '../../widgets/web_view/web_view.dart';
import 'router.dart';

/// Shared top-level screens any feature opens, signed in or out (e.g. the
/// sign-up Terms link): the in-app web page and the image viewer. Each needs
/// its args as `extra`; without them it goes home.
@immutable
abstract final class CommonRoutes {
  const CommonRoutes._();

  /// Paths the session redirect leaves alone.
  static const Set<String> open = {
    AppWebViewScreen.routeName,
    ImageViewerScreen.routeName,
  };

  static final List<RouteBase> routes = [
    appRoute(
      path: AppWebViewScreen.routeName,
      redirect: requireExtra<WebPageArgs>(signedInHome),
      builder: (_, state) =>
          AppWebViewScreen(args: state.extra! as WebPageArgs),
    ),
    appRoute(
      path: ImageViewerScreen.routeName,
      redirect: requireExtra<ImageViewerArgs>(signedInHome),
      builder: (_, state) =>
          ImageViewerScreen(args: state.extra! as ImageViewerArgs),
    ),
  ];
}
