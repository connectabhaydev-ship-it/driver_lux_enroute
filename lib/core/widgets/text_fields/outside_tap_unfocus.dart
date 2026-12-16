import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../extensions/context_extensions.dart';

/// Closes the keyboard on a real tap outside a text field, not on a scroll.
///
/// A field's `onTapOutside` fires on finger down, before a scroll is known,
/// and `onTapUpOutside` fires after a scroll too. This compares both
/// positions: the finger must lift where it landed. Pass both callbacks from
/// [builder] to the field.
class OutsideTapUnfocus extends StatefulWidget {
  const OutsideTapUnfocus({required this.builder, super.key});

  final Widget Function(
    BuildContext context,
    TapRegionCallback onTapOutside,
    TapRegionUpCallback onTapUpOutside,
  )
  builder;

  @override
  State<OutsideTapUnfocus> createState() => _OutsideTapUnfocusState();
}

class _OutsideTapUnfocusState extends State<OutsideTapUnfocus> {
  PointerDownEvent? _down;

  void _onDown(PointerDownEvent event) => _down = event;

  void _onUp(PointerUpEvent event) {
    final down = _down;
    _down = null;
    if (down == null || down.pointer != event.pointer) return;
    // The distance at which a scroll view starts scrolling on this device.
    final slop = computeHitSlop(
      event.kind,
      MediaQuery.maybeGestureSettingsOf(context),
    );
    if ((event.position - down.position).distance <= slop) context.unfocus();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _onDown, _onUp);
}
