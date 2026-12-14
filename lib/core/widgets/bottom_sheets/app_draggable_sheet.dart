import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';
import '../../extensions/extensions.dart';
import '../../widget_keys/widget_keys.dart';
import '../measure_size.dart';
import 'app_sheet_handle.dart';

/// White sheet over a map with the large drag handle ([AppSheetHandle]).
/// Drag it down to see the map and up to open it; it snaps to
/// [initialSize] in between and never opens past its content. The handle
/// stays pinned while the content scrolls under it.
///
/// Sizes are fractions of the space it is given. [child] is the content
/// below the handle (the caller pads it). [onExtentChanged] reports the
/// sheet's height as that fraction, e.g. to float buttons just above it.
class AppDraggableSheet extends StatefulWidget {
  const AppDraggableSheet({
    required this.child,
    this.onExtentChanged,
    this.minSize = AppSizes.draggableSheetMin,
    this.initialSize = AppSizes.draggableSheetInitial,
    this.maxSize = AppSizes.draggableSheetMax,
    super.key = CommonWidgetKeys.draggableSheet,
  });

  final Widget child;
  final ValueChanged<double>? onExtentChanged;
  final double minSize;
  final double initialSize;
  final double maxSize;

  @override
  State<AppDraggableSheet> createState() => _AppDraggableSheetState();
}

class _AppDraggableSheetState extends State<AppDraggableSheet> {
  /// Content height, so the sheet opens only as far as its content.
  final _contentHeight = ValueNotifier<double?>(null);

  /// Kept as the same list until the value changes: the sheet compares snap
  /// sizes by identity and re-snaps on every new list, which made it jump
  /// while its content resized.
  List<double> _snapSizes = const [];

  /// Last reported extent, re-capped when the content shrinks.
  double? _extent;

  /// Reports every size change, not only drags: an untouched sheet silently
  /// takes a new initial or max size when its content grows, which left
  /// buttons floated above it hidden under the sheet.
  final _controller = DraggableScrollableController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  /// The controller also notifies while the sheet rebuilds (a replaced
  /// extent), so report after the frame. Drags are still reported at once by
  /// the notification listener below.
  void _onControllerChanged() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _controller.isAttached) _report(_controller.size);
    });
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onControllerChanged)
      ..dispose();
    _contentHeight.dispose();
    super.dispose();
  }

  List<double> _snapSizesFor(double initialSize, double maxSize) {
    final snapAt = initialSize < maxSize ? initialSize : null;
    final current = _snapSizes.isEmpty ? null : _snapSizes.first;
    if (snapAt != current) {
      _snapSizes = snapAt == null ? const [] : [snapAt];
    }
    return _snapSizes;
  }

  void _report(double extent) {
    if (extent == _extent) return;
    _extent = extent;
    widget.onExtentChanged?.call(extent);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ValueListenableBuilder<double?>(
        valueListenable: _contentHeight,
        builder: (context, contentHeight, _) {
          final maxSize = contentHeight == null
              ? widget.maxSize
              : (contentHeight / constraints.maxHeight).clamp(
                  widget.minSize,
                  widget.maxSize,
                );
          final initialSize = math.min(widget.initialSize, maxSize);
          // The sheet caps itself without a notification; report the cap
          // after this frame (listeners may rebuild).
          final capped = math.min(_extent ?? initialSize, maxSize);
          if (capped != _extent) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _report(capped);
            });
          }
          return NotificationListener<DraggableScrollableNotification>(
            onNotification: (notification) {
              _report(notification.extent);
              return false;
            },
            child: DraggableScrollableSheet(
              controller: _controller,
              initialChildSize: initialSize,
              minChildSize: widget.minSize,
              maxChildSize: maxSize,
              snap: true,
              snapSizes: _snapSizesFor(initialSize, maxSize),
              builder: (context, scrollController) => ClipRRect(
                borderRadius: AppRadius.bottomSheet,
                child: ColoredBox(
                  color: context.colors.surface,
                  child: CustomScrollView(
                    controller: scrollController,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    slivers: [
                      // Pinned inside the scroll view, so it stays in place
                      // and still drags the sheet.
                      PinnedHeaderSliver(
                        child: ColoredBox(
                          color: context.colors.surface,
                          child: const AppSheetHandle(),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: MeasureSize(
                          onChange: (size) => _contentHeight.value =
                              AppSheetHandle.height + size.height,
                          child: SafeArea(top: false, child: widget.child),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
