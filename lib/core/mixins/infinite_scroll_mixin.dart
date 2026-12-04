import 'package:flutter/widgets.dart';

import '../constants/app_constants.dart';

/// Calls `onFetch` when a list is scrolled near its end.
/// Attach in `initState`, detach in `dispose`.
mixin InfiniteScrollMixin {
  VoidCallback? _scrollListener;

  void attachScrollListener({
    required ScrollController scrollController,
    required bool Function() isLoading,
    required VoidCallback onFetch,
    double offset = AppConstants.scrollOffset,
    bool Function()? canFetchMore,
  }) {
    detachScrollListener(scrollController);

    _scrollListener = () {
      if (!scrollController.hasClients) return;
      final position = scrollController.position;
      if (position.pixels < position.maxScrollExtent - offset) return;
      if (isLoading()) return;
      if (canFetchMore != null && !canFetchMore()) return;
      onFetch();
    };
    scrollController.addListener(_scrollListener!);
  }

  void detachScrollListener(ScrollController scrollController) {
    final listener = _scrollListener;
    if (listener == null) return;
    scrollController.removeListener(listener);
    _scrollListener = null;
  }
}
