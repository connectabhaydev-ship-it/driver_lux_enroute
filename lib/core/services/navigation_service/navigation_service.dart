import 'package:flutter/widgets.dart';

/// Holds the global navigator key used by GoRouter.
abstract class BaseNavigationService {
  GlobalKey<NavigatorState> get navigatorStateKey;
}

class NavigationService implements BaseNavigationService {
  @override
  final GlobalKey<NavigatorState> navigatorStateKey =
      GlobalKey<NavigatorState>();
}
