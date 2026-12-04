import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Reports its [child]'s laid-out size through [onChange] whenever it
/// changes (e.g. to fit a sheet's height to its content).
class MeasureSize extends SingleChildRenderObjectWidget {
  const MeasureSize({required this.onChange, super.key, super.child});

  final ValueChanged<Size> onChange;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderMeasureSize(onChange);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderMeasureSize renderObject,
  ) => renderObject.onChange = onChange;
}

/// Render object behind [MeasureSize].
class RenderMeasureSize extends RenderProxyBox {
  RenderMeasureSize(this.onChange);

  /// Called with the new size after layout.
  ValueChanged<Size> onChange;
  Size? _lastSize;

  @override
  void performLayout() {
    super.performLayout();
    if (size == _lastSize) return;
    _lastSize = size;
    // Reported after the frame: listeners may rebuild, which isn't
    // allowed during layout.
    WidgetsBinding.instance.addPostFrameCallback((_) => onChange(size));
  }
}
