import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../design_system/tokens/app_motion.dart';

/// Swaps a loading [skeleton] for the real [child] without a flash.
///
/// A plain cross-fade has both sides half transparent midway, so the screen
/// background shines through. Here the new side is fully visible at once,
/// underneath, and only the old one fades out on top of it.
///
/// An `EntranceAnimation` inside skips its entrance once a skeleton was shown:
/// the content replaces its own placeholder instead of fading in from blank.
/// For a widget that is its own skeleton use `skeletonize(loading: …)`; inside
/// a `CustomScrollView` use [SkeletonSwitcher.sliver].
/// With "reduce motion" on, the change is instant.
class SkeletonSwitcher extends StatefulWidget {
  const SkeletonSwitcher({
    required this.loading,
    required this.skeleton,
    required this.child,
    this.fade = true,
    super.key,
  }) : _sliver = false;

  /// [skeleton] and [child] are slivers of a list that scrolls down.
  const SkeletonSwitcher.sliver({
    required this.loading,
    required this.skeleton,
    required this.child,
    this.fade = true,
    super.key,
  }) : _sliver = true;

  final bool loading;
  final Widget skeleton;
  final Widget child;

  /// False swaps at once, for a [child] whose layout the skeleton can't
  /// match (a reversed chat list): a fading skeleton would show over it.
  final bool fade;
  final bool _sliver;

  /// Whether [context] is inside a switcher that has shown its skeleton.
  static bool hasShownSkeleton(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_SkeletonSwitcherScope>()?.shown ??
      false;

  @override
  State<SkeletonSwitcher> createState() => _SkeletonSwitcherState();
}

class _SkeletonSwitcherState extends State<SkeletonSwitcher> {
  late bool _shown = widget.loading;

  @override
  void didUpdateWidget(SkeletonSwitcher oldWidget) {
    super.didUpdateWidget(oldWidget);
    _shown = _shown || widget.loading;
  }

  @override
  Widget build(BuildContext context) => _SkeletonSwitcherScope(
    shown: _shown,
    child: AnimatedSwitcher(
      duration: !widget.fade || MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppMotion.normal,
      transitionBuilder: widget._sliver ? _sliverFade : _boxFade,
      layoutBuilder: widget._sliver ? _sliverLayout : _boxLayout,
      child: KeyedSubtree(
        key: ValueKey<bool>(widget.loading),
        child: widget.loading ? widget.skeleton : widget.child,
      ),
    ),
  );

  static Widget _boxFade(Widget child, Animation<double> animation) =>
      FadeTransition(opacity: _OutgoingFade(animation), child: child);

  static Widget _sliverFade(Widget child, Animation<double> animation) =>
      SliverFadeTransition(opacity: _OutgoingFade(animation), sliver: child);

  /// The old side on top; same constraints as without the switcher.
  static Widget _boxLayout(Widget? current, List<Widget> previous) => Stack(
    alignment: AlignmentDirectional.topStart,
    fit: StackFit.passthrough,
    children: [?current, ...previous],
  );

  static Widget _sliverLayout(Widget? current, List<Widget> previous) =>
      _SliverOverlay(children: [?current, ...previous]);
}

/// Opaque while its side is shown, fading only once that side is leaving.
/// Goes by the status, not by in/out curves: a side that leaves before its own
/// entrance ended would keep the "in" curve and vanish without a fade.
class _OutgoingFade extends Animation<double>
    with AnimationWithParentMixin<double> {
  _OutgoingFade(this.parent);

  @override
  final Animation<double> parent;

  @override
  double get value => switch (parent.status) {
    AnimationStatus.forward || AnimationStatus.completed => 1,
    AnimationStatus.reverse => AppMotion.skeletonFade.transform(parent.value),
    AnimationStatus.dismissed => 0,
  };
}

class _SkeletonSwitcherScope extends InheritedWidget {
  const _SkeletonSwitcherScope({required this.shown, required super.child});

  final bool shown;

  @override
  bool updateShouldNotify(_SkeletonSwitcherScope oldWidget) =>
      shown != oldWidget.shown;
}

/// A `Stack` for slivers (Flutter has none): the first child sets the size and
/// takes the taps, the others are only painted on top of it.
class _SliverOverlay extends MultiChildRenderObjectWidget {
  const _SliverOverlay({required super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverOverlay();
}

class _RenderSliverOverlay extends RenderSliver
    with
        ContainerRenderObjectMixin<
          RenderSliver,
          SliverPhysicalContainerParentData
        > {
  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! SliverPhysicalContainerParentData) {
      child.parentData = SliverPhysicalContainerParentData();
    }
  }

  @override
  void performLayout() {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(constraints, parentUsesSize: true);
    }
    final current = firstChild?.geometry ?? SliverGeometry.zero;
    // An old side may be longer than the new one.
    geometry = childCount > 1 && current.scrollOffsetCorrection == null
        ? current.copyWith(hasVisualOverflow: true)
        : current;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (child.geometry!.visible) context.paintChild(child, offset);
    }
  }

  @override
  bool hitTestChildren(
    SliverHitTestResult result, {
    required double mainAxisPosition,
    required double crossAxisPosition,
  }) =>
      firstChild?.hitTest(
        result,
        mainAxisPosition: mainAxisPosition,
        crossAxisPosition: crossAxisPosition,
      ) ??
      false;

  @override
  double childMainAxisPosition(RenderSliver child) => 0;

  /// Every child starts where this sliver starts.
  @override
  void applyPaintTransform(RenderObject child, Matrix4 transform) {}

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) {
    if (firstChild case final child?) visitor(child);
  }
}
