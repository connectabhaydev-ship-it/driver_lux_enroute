import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../services/location_service/geo_point.dart';
import '../../services/logger_service/logger_service.dart';
import '../../utils/geo_utils.dart';
import '../../widget_keys/widget_keys.dart';
import 'map_focus_button.dart';
import 'map_label_bitmap.dart';

/// What an [AppMapMarker] marks; picks its icon.
enum AppMapMarkerType {
  /// Yellow dot.
  pickup,

  /// Black dot.
  dropOff,

  /// Yellow pin (the user's position); its tip sits on the point.
  location,

  /// Top-down car (the driver's live position), centred on the point and
  /// turned to its heading.
  driver,
}

/// How an [AppMapMarker] gets to a new point. With "reduce motion" on,
/// every marker snaps.
enum AppMapMarkerMotion {
  /// Jumps there.
  snap,

  /// A short move ([AppMotion.mapMarkerSettle]), e.g. a stopped car's
  /// last fix.
  settle,

  /// Glides at a steady pace over the time since its previous point
  /// (capped at [AppMotion.mapMarkerFollowMax]), so a moving car arrives as
  /// the next fix comes in.
  follow,
}

/// A marker on [AppMap].
@immutable
class AppMapMarker {
  const AppMapMarker({
    required this.point,
    required this.type,
    this.label,
    this.detail,
    this.rotation,
    this.motion = AppMapMarkerMotion.snap,
  });

  final GeoPoint point;
  final AppMapMarkerType type;

  /// Small chip shown above the marker, always open; none when null.
  final String? label;

  /// Second line of the [label] chip (e.g. the address), up to
  /// [AppConstants.mapLabelAddressMaxLines] lines;
  /// ignored without a [label].
  final String? detail;

  /// Degrees clockwise from north (e.g. a car's heading); the marker lies
  /// flat on the map and turns with it. Null keeps the last rotation shown
  /// (none at first), so a stopped car doesn't snap to north.
  final double? rotation;

  final AppMapMarkerMotion motion;

  @override
  bool operator ==(Object other) =>
      other is AppMapMarker &&
      other.point == point &&
      other.type == type &&
      other.label == label &&
      other.detail == detail &&
      other.rotation == rotation &&
      other.motion == motion;

  @override
  int get hashCode => Object.hash(point, type, label, detail, rotation, motion);
}

/// Where a marker is drawn and how it is turned.
@immutable
class _MarkerPose {
  const _MarkerPose(this.point, this.rotation);

  final GeoPoint point;
  final double? rotation;

  @override
  bool operator ==(Object other) =>
      other is _MarkerPose &&
      other.point == point &&
      other.rotation == rotation;

  @override
  int get hashCode => Object.hash(point, rotation);
}

/// A marker moving [from] → [to], started at [start] on the map's clock.
@immutable
class _MarkerGlide {
  const _MarkerGlide({
    required this.from,
    required this.to,
    required this.start,
    required this.duration,
    required this.curve,
  });

  final _MarkerPose from;
  final _MarkerPose to;
  final Duration start;
  final Duration duration;
  final Curve curve;

  /// Progress (0–1) at [now].
  double progress(Duration now) =>
      ((now - start).inMicroseconds / duration.inMicroseconds).clamp(0, 1);

  /// The pose at progress [t]; rotation turns the short way round.
  _MarkerPose at(double t) {
    final k = curve.transform(t);
    return _MarkerPose(
      GeoUtils.lerp(from.point, to.point, k),
      GeoUtils.turn(from.rotation, to.rotation, k),
    );
  }
}

/// The app's map (Google Maps). Shows [markers] and a [route] line and keeps
/// them in view; reports camera moves for a centre-pin picker. Moving
/// markers (`settle` / `follow`, e.g. the driver's car) glide at about
/// 10 FPS ([AppMotion.mapMarkerFrame]) without moving the camera; the camera
/// fits again only when the fixed pins or the route's end change (a route
/// shrinking behind the car doesn't), or when the user moved the map away and
/// left it alone for [AppMotion.mapAutoRefitDelay] (switch:
/// [AppConstants.mapAutoRefit]). Takes and
/// returns [GeoPoint]s, so features never touch the maps package.
///
/// ```dart
/// AppMap(markers: [AppMapMarker(point: p, type: AppMapMarkerType.pickup)], route: path)
/// AppMap(initialTarget: here, onCameraIdle: cubit.cameraIdle) // pin picker
/// AppMap(markers: …, onFocus: cubit.focus) // with the focus button
/// AppMap(key: mapKey, showRecenter: false, …) // screen places its own refit
/// ```
class AppMap extends StatefulWidget {
  const AppMap({
    this.initialTarget,
    this.markers = const [],
    this.route = const [],
    this.padding = EdgeInsets.zero,
    this.onCameraMoveStarted,
    this.onCameraIdle,
    this.onFocus,
    this.showRecenter = true,
    super.key,
  });

  /// Where the camera starts; else the first marker, else a default city.
  final GeoPoint? initialTarget;
  final List<AppMapMarker> markers;
  final List<GeoPoint> route;

  /// Space covered by overlays (a sheet, a header); the map keeps its
  /// content and Google logo clear of it.
  final EdgeInsets padding;

  final VoidCallback? onCameraMoveStarted;

  /// Camera stopped: the point now under the map centre. A map with this
  /// (a pin picker) never refits by itself: that would undo the user's pick.
  final ValueChanged<GeoPoint>? onCameraIdle;

  /// Shows the [MapFocusButton]; a tap asks for the driver's position
  /// (null when unavailable) and centres the map on it.
  final Future<GeoPoint?> Function()? onFocus;

  /// Shows the refit button ([MapFocusButton.recenter], above the focus
  /// button) while there is something to refit: fits the route and every
  /// marker again, or returns to [initialTarget] when there are none. Off
  /// only where the screen places its own (e.g. above a moving sheet) and
  /// calls [AppMapState.recenter], or on a single-pin map with the focus
  /// button.
  final bool showRecenter;

  /// Every point a fitted camera keeps in view: the whole route and all
  /// markers (a car or a pin can be off the route line).
  @visibleForTesting
  static List<GeoPoint> fitPoints(
    List<AppMapMarker> markers,
    List<GeoPoint> route,
  ) => [...route, for (final m in markers) m.point];

  @override
  State<AppMap> createState() => AppMapState();
}

/// Public so a screen that places its own [MapFocusButton] (e.g. above a
/// moving sheet) can call [recenter] through a `GlobalKey<AppMapState>`.
class AppMapState extends State<AppMap> with SingleTickerProviderStateMixin {
  GoogleMapController? _controller;

  /// The route this map sits on; a fit waits until no screen covers it.
  ModalRoute<Object?>? _route;

  /// The covering screen's transition a queued fit is waiting on.
  Animation<double>? _coveredBy;

  /// A fit is already scheduled for after the next frame.
  bool _fitQueued = false;

  /// Fingers on the map now.
  int _fingers = 0;

  /// The map was touched since the app last moved the camera, so a camera
  /// move now is the user's (a fling or double-tap zoom outlives the touch).
  bool _touched = false;

  /// The user moved the camera away from the fitted content.
  bool _offPosition = false;

  /// Fits the content again once the moved map is left alone.
  Timer? _autoRefit;

  /// Camera moves are lost while the app is hidden (the driver is in a
  /// navigation app), so the wait starts again when it is back.
  late final AppLifecycleListener _lifecycle;

  /// What the label chips were drawn with; they redraw only when it changes.
  Object? _labelLook;
  late LatLng _center = _latLng(
    widget.initialTarget ??
        (widget.markers.isEmpty
            ? AppConstants.defaultMapCenter
            : widget.markers.first.point),
  );

  static final _icons = {
    AppMapMarkerType.pickup: AssetMapBitmap(
      Assets.images.pickupMarker.path,
      width: AppSizes.mapStopMarker,
    ),
    AppMapMarkerType.dropOff: AssetMapBitmap(
      Assets.images.dropOffMarker.path,
      width: AppSizes.mapStopMarker,
    ),
    AppMapMarkerType.location: AssetMapBitmap(
      Assets.images.locationMarker.path,
      height: AppSizes.mapMarker,
    ),
    AppMapMarkerType.driver: AssetMapBitmap(
      Assets.images.driverMarker.path,
      height: AppSizes.mapDriverMarker,
    ),
  };

  /// Dots are centred on their point; the pin's tip sits on it.
  static const _centreAnchor = Offset(0.5, 0.5);
  static const _bottomAnchor = Offset(0.5, 1);

  /// Drives marker glides; runs only while one is under way.
  late final Ticker _ticker = createTicker(_onTick);

  /// When the last glide frame was drawn (on [_now]).
  Duration _drawnAt = Duration.zero;

  /// The route line, rebuilt only when the route or its colour changes
  /// (not on every glide frame).
  Set<Polyline> _routeLines = const {};
  List<GeoPoint>? _linesRoute;
  Color? _linesColor;

  /// The map's clock for glides and the gap between a marker's points:
  /// the frame's time stamp (markers move and glide only while building or
  /// ticking a frame), so glides keep the frame pace.
  static Duration get _now =>
      SchedulerBinding.instance.currentSystemFrameTimeStamp;

  /// Glides under way, by marker id.
  final Map<String, _MarkerGlide> _glides = {};

  /// When each marker last got a new point (on [_now]).
  final Map<String, Duration> _movedAt = {};

  /// Where each marker is drawn right now (mid-glide too), by marker id.
  late final _poses = ValueNotifier<Map<String, _MarkerPose>>({
    for (final m in widget.markers)
      _markerId(m): _MarkerPose(m.point, m.rotation),
  });

  static String _markerId(AppMapMarker m) => m.type.name;

  /// The id on the native map. A pin's id holds its point, so a moved pin is
  /// removed and drawn again: moving the existing one can leave it at its old
  /// place when another screen covers the map. Cars keep one id and glide.
  static String _mapMarkerId(AppMapMarker m) =>
      m.motion == AppMapMarkerMotion.snap
      ? '${_markerId(m)}@${m.point.latitude},${m.point.longitude}'
      : _markerId(m);

  /// Label chips drawn so far, by [_labelKey]; redrawn on a theme change.
  final _labels = ValueNotifier<Map<String, BitmapDescriptor>>(const {});

  static String _labelKey(AppMapMarker m) =>
      '${m.type.name}|${m.label}|${m.detail}';

  /// How far above its point a marker's image reaches.
  static double _markerTop(AppMapMarkerType type) => switch (type) {
    AppMapMarkerType.location => AppSizes.mapMarker,
    AppMapMarkerType.driver => AppSizes.mapDriverMarker / 2,
    AppMapMarkerType.pickup ||
    AppMapMarkerType.dropOff => AppSizes.mapStopMarker / 2,
  };

  /// Room the label chips need above and beside their markers. Only the top
  /// goes into the map padding; the sides widen the fit padding instead, so
  /// the Google logo (bottom-left of the padded area) stays in its corner.
  EdgeInsets _labelRoom = EdgeInsets.zero;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _autoRefit?.cancel(),
      onShow: _scheduleAutoRefit,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _route = ModalRoute.of(context);
    final look = (
      _labelStyle,
      _detailStyle,
      context.colors,
      MediaQuery.textScalerOf(context),
      MediaQuery.devicePixelRatioOf(context),
    );
    if (look == _labelLook) return;
    _labelLook = look;
    _labelRoom = _measureLabelRoom();
    _labels.value = const {};
    unawaited(_drawLabels());
  }

  /// Chip caption: semi-bold, in the text colour.
  TextStyle? get _labelStyle => context.text.labelSmall?.copyWith(
    color: context.colors.onSurface,
    fontWeight: AppFonts.semiBold,
  );

  /// Chip address: softer than the caption.
  TextStyle? get _detailStyle =>
      context.text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant);

  /// Chip border: black for the drop-off, the yellow accent otherwise.
  static Color _labelBorder(AppMapMarkerType type, ColorScheme colors) =>
      switch (type) {
        AppMapMarkerType.dropOff => colors.primary,
        AppMapMarkerType.pickup ||
        AppMapMarkerType.location ||
        AppMapMarkerType.driver => colors.tertiary,
      };

  /// How far the widest / tallest chip pokes past the bounds padding.
  EdgeInsets _measureLabelRoom() {
    final style = _labelStyle;
    if (style == null) return EdgeInsets.zero;
    final textScaler = MediaQuery.textScalerOf(context);
    var (top, side) = (0.0, 0.0);
    for (final m in widget.markers) {
      final label = AppConstants.showMapLabels ? m.label : null;
      if (label == null) continue;
      final size = MapLabelBitmap.measure(
        text: label,
        style: style,
        detail: m.detail,
        detailStyle: _detailStyle,
        bottomInset: _markerTop(m.type) + AppSpacing.xs,
        textScaler: textScaler,
      );
      top = math.max(top, size.height - _fitPadding);
      side = math.max(side, size.width / 2 - _fitPadding);
    }
    return EdgeInsets.only(left: side, top: top, right: side);
  }

  /// Space kept between the fitted content and the map edge.
  static const double _fitPadding = AppSpacing.xl;

  /// Draws the chips of labelled markers not drawn yet.
  Future<void> _drawLabels() async {
    final colors = context.colors;
    final style = _labelStyle;
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    final textScaler = MediaQuery.textScalerOf(context);
    if (style == null) return;
    for (final m in widget.markers) {
      final label = AppConstants.showMapLabels ? m.label : null;
      final key = _labelKey(m);
      if (label == null || _labels.value.containsKey(key)) continue;
      final icon = await MapLabelBitmap.render(
        text: label,
        style: style,
        detail: m.detail,
        detailStyle: _detailStyle,
        background: colors.surface,
        border: _labelBorder(m.type, colors),
        shadow: colors.shadow,
        bottomInset: _markerTop(m.type) + AppSpacing.xs,
        pixelRatio: pixelRatio,
        textScaler: textScaler,
      );
      if (!mounted) return;
      _labels.value = {..._labels.value, key: icon};
    }
  }

  static LatLng _latLng(GeoPoint p) => LatLng(p.latitude, p.longitude);

  @override
  void didUpdateWidget(AppMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final moved =
        !_sameList(_fixed(oldWidget.markers), _fixed(widget.markers)) ||
        _routeEnd(oldWidget.route) != _routeEnd(widget.route);
    if (!_sameList(oldWidget.markers, widget.markers)) {
      _movePoses();
      _labelRoom = _measureLabelRoom();
      unawaited(_drawLabels());
    }
    if (moved) _queueFit();
  }

  /// Fits after the frame (so new label padding is applied) and once the
  /// map is uncovered: a camera move on a map still hidden behind a closing
  /// screen is lost or misplaced.
  void _queueFit() {
    if (_fitQueued) return;
    _fitQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fitQueued = false;
      if (!mounted) return;
      final covered = _route?.secondaryAnimation;
      if (covered == null || covered.isDismissed) {
        unawaited(_fitContent());
        return;
      }
      if (_coveredBy != null) return;
      _coveredBy = covered..addStatusListener(_onCoverChanged);
    });
    // An idle screen (the auto refit's timer) has no frame coming.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _onCoverChanged(AnimationStatus status) {
    if (!status.isDismissed) return;
    _stopWaitingForCover();
    _queueFit();
  }

  void _stopWaitingForCover() {
    _coveredBy?.removeStatusListener(_onCoverChanged);
    _coveredBy = null;
  }

  void _onFingerDown(PointerDownEvent _) {
    _fingers++;
    _touched = true;
    _autoRefit?.cancel();
  }

  void _onFingerUp(PointerEvent _) {
    _fingers = math.max(0, _fingers - 1);
    _scheduleAutoRefit();
  }

  void _onCameraMove(CameraPosition position) {
    _center = position.target;
    if (_touched || _fingers > 0) _offPosition = true;
  }

  void _onCameraIdle() {
    widget.onCameraIdle?.call(GeoPoint(_center.latitude, _center.longitude));
    _scheduleAutoRefit();
  }

  /// (Re)starts the wait for the automatic refit, if the user moved the map
  /// away and no finger is on it. Local only: no request is made.
  void _scheduleAutoRefit() {
    if (!AppConstants.mapAutoRefit || widget.onCameraIdle != null) return;
    if (!_offPosition || _fingers > 0) return;
    _autoRefit?.cancel();
    _autoRefit = Timer(AppMotion.mapAutoRefitDelay, _queueFit);
  }

  /// The app is moving the camera itself: no automatic refit is due.
  void _onAppCameraMove() {
    _autoRefit?.cancel();
    _touched = false;
    _offPosition = false;
  }

  /// Markers that stay put (pins); moving ones never move the camera.
  static List<AppMapMarker> _fixed(List<AppMapMarker> markers) => [
    for (final m in markers)
      if (m.motion == AppMapMarkerMotion.snap) m,
  ];

  /// Where a route ends; a new end (a new leg or destination) refits the
  /// camera, a route shrinking behind the car (a new start) doesn't.
  static GeoPoint? _routeEnd(List<GeoPoint> route) =>
      route.isEmpty ? null : route.last;

  /// Moves each marker to its new point: snaps, or starts a glide from
  /// where it is drawn now.
  void _movePoses() {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final now = _now;
    final shown = _poses.value;
    final next = <String, _MarkerPose>{};
    for (final m in widget.markers) {
      final id = _markerId(m);
      final from = shown[id];
      final target = _glides[id]?.to ?? from;
      final to = _MarkerPose(m.point, m.rotation ?? target?.rotation);
      if (from == null || to == target) {
        next[id] = from ?? to;
        continue;
      }
      final gap = now - (_movedAt[id] ?? now);
      _movedAt[id] = now;
      final jump = GeoUtils.distance(from.point, to.point);
      final duration = reduceMotion || jump > TrackingConstants.snapMeters
          ? Duration.zero
          : switch (m.motion) {
              AppMapMarkerMotion.snap => Duration.zero,
              AppMapMarkerMotion.settle => AppMotion.mapMarkerSettle,
              // After a long silence (the app was in the background) the
              // car catches up at once instead of trailing behind.
              AppMapMarkerMotion.follow =>
                gap < AppMotion.mapMarkerSettle ||
                        gap > AppMotion.mapMarkerLongGap
                    ? AppMotion.mapMarkerSettle
                    : gap > AppMotion.mapMarkerFollowMax
                    ? AppMotion.mapMarkerFollowMax
                    : gap,
            };
      if (duration == Duration.zero) {
        _glides.remove(id);
        next[id] = to;
        continue;
      }
      _glides[id] = _MarkerGlide(
        from: from,
        to: to,
        start: now,
        duration: duration,
        // A moving car keeps a steady pace; a settle eases in.
        curve: m.motion == AppMapMarkerMotion.follow
            ? Curves.linear
            : AppMotion.standard,
      );
      next[id] = from;
    }
    _glides.removeWhere((id, _) => !next.containsKey(id));
    _movedAt.removeWhere((id, _) => !next.containsKey(id));
    _poses.value = next;
    if (_glides.isEmpty) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      unawaited(_ticker.start());
    }
  }

  void _onTick(Duration _) {
    final now = _now;
    if (now - _drawnAt < AppMotion.mapMarkerFrame) return;
    _drawnAt = now;
    final poses = {..._poses.value};
    _glides.removeWhere((id, glide) {
      final t = glide.progress(now);
      poses[id] = glide.at(t);
      return t >= 1;
    });
    _poses.value = poses;
    if (_glides.isEmpty) _ticker.stop();
  }

  static bool _sameList<T>(List<T> a, List<T> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

  @override
  void dispose() {
    _stopWaitingForCover();
    _autoRefit?.cancel();
    _lifecycle.dispose();
    _controller?.dispose();
    _labels.dispose();
    _ticker.dispose();
    _poses.dispose();
    super.dispose();
  }

  /// Zooms to the route and all markers. Camera moves can fail before the
  /// map is laid out (e.g. bounds on a zero-size map), so a failure is logged
  /// and the map keeps its initial position instead of crashing.
  Future<void> _fitContent({bool animate = true}) async {
    _onAppCameraMove();
    try {
      await _moveToContent(animate: animate);
    } on PlatformException catch (e, s) {
      AppLogger.warning(
        'Map camera fit failed',
        tag: 'AppMap',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// Moves the camera back so the whole route and every marker (pins and
  /// car) are in view, e.g. after the user panned away; with none, back to
  /// [AppMap.initialTarget]. Markers and route are left as they are.
  Future<void> recenter() => _fitContent();

  /// Centres the map on the point [locate] returns (null: stays put).
  Future<void> focusOn(Future<GeoPoint?> Function() locate) async {
    final point = await locate();
    final controller = _controller;
    if (point == null || controller == null || !mounted) return;
    _onAppCameraMove();
    try {
      await controller.animateCamera(
        CameraUpdate.newLatLngZoom(_latLng(point), AppConstants.mapStreetZoom),
      );
    } on PlatformException catch (e, s) {
      AppLogger.warning(
        'Map focus failed',
        tag: 'AppMap',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// One place, or places side by side (the car at the pickup), centres at
  /// street zoom (such small bounds would zoom in all the way); places
  /// further apart fit their bounds.
  Future<void> _moveToContent({required bool animate}) async {
    final controller = _controller;
    final points = AppMap.fitPoints(widget.markers, widget.route);
    if (controller == null) return;
    final move = animate ? controller.animateCamera : controller.moveCamera;
    if (points.isEmpty) {
      // Nothing to fit (a pin picker): back to where the map started.
      final start = widget.initialTarget;
      if (start != null) {
        await move(
          CameraUpdate.newLatLngZoom(
            _latLng(start),
            AppConstants.mapStreetZoom,
          ),
        );
      }
      return;
    }
    final lats = points.map((p) => p.latitude);
    final lngs = points.map((p) => p.longitude);
    final southwest = GeoPoint(lats.reduce(math.min), lngs.reduce(math.min));
    final northeast = GeoPoint(lats.reduce(math.max), lngs.reduce(math.max));
    if (GeoUtils.distance(southwest, northeast) <
        AppConstants.mapMinFitMeters) {
      await move(
        CameraUpdate.newLatLngZoom(
          _latLng(GeoUtils.lerp(southwest, northeast, 0.5)),
          AppConstants.mapStreetZoom,
        ),
      );
      return;
    }
    await move(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: _latLng(southwest),
          northeast: _latLng(northeast),
        ),
        _boundsPadding(),
      ),
    );
  }

  /// The fit padding with the chips' side room, applied on every side by
  /// the maps SDK. Capped so the padded map keeps at least half its short
  /// side for the content: too much padding on a small map (a ride card, a
  /// map above a sheet) makes the fit fail (Android) or zoom out (iOS).
  double _boundsPadding() {
    final wanted = _fitPadding + _labelRoom.left;
    final size = context.size;
    if (size == null || size.isEmpty) return _fitPadding;
    final viewport = widget.padding + EdgeInsets.only(top: _labelRoom.top);
    final shortSide = math.min(
      size.width - viewport.horizontal,
      size.height - viewport.vertical,
    );
    final cap = shortSide * _maxPaddingShare;
    return math.max(math.min(wanted, cap), 0);
  }

  /// Most of the padded map's short side one padding edge may take.
  static const double _maxPaddingShare = 0.25;

  /// A map with no pins, route or start has nothing to go back to.
  bool get _hasRefitTarget =>
      widget.markers.isNotEmpty ||
      widget.route.isNotEmpty ||
      widget.initialTarget != null;

  @override
  Widget build(BuildContext context) {
    final map = _map(context);
    final onFocus = widget.onFocus;
    // Not decided by the content: a new parent would recreate the map.
    if (onFocus == null && !widget.showRecenter) return map;
    final showRecenter = widget.showRecenter && _hasRefitTarget;
    // Kept clear of the overlays the map is padded for.
    return Stack(
      children: [
        Positioned.fill(child: map),
        Positioned(
          // Same inset as the floating back buttons.
          right: widget.padding.right + AppSpacing.screenHorizontal,
          bottom: widget.padding.bottom + AppSpacing.lg,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showRecenter)
                MapFocusButton.recenter(
                  // Its default key is the focus button's, shown below it.
                  key: onFocus == null
                      ? null
                      : CommonWidgetKeys.mapRecenterButton,
                  onTap: () => unawaited(recenter()),
                ),
              if (showRecenter && onFocus != null) AppSpacing.vGapMd,
              if (onFocus != null)
                MapFocusButton(onTap: () => unawaited(focusOn(onFocus))),
            ],
          ),
        ),
      ],
    );
  }

  Widget _map(BuildContext context) {
    // Only watches touches; the map still handles every gesture.
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _onFingerDown,
      onPointerUp: _onFingerUp,
      onPointerCancel: _onFingerUp,
      child: ValueListenableBuilder(
        valueListenable: _labels,
        builder: (context, labels, _) => ValueListenableBuilder(
          valueListenable: _poses,
          builder: (context, poses, _) => _googleMap(context, labels, poses),
        ),
      ),
    );
  }

  /// One route line under a stable id, reused until the route changes.
  Set<Polyline> _lines(Color color) {
    if (identical(_linesRoute, widget.route) && color == _linesColor) {
      return _routeLines;
    }
    _linesRoute = widget.route;
    _linesColor = color;
    return _routeLines = {
      if (widget.route.length > 1)
        Polyline(
          polylineId: const PolylineId('route'),
          points: [for (final p in widget.route) _latLng(p)],
          color: color,
          width: AppSizes.mapRouteWidth,
          // Mitered joints spike at sharp turns; round ones follow the road.
          jointType: JointType.round,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
        ),
    };
  }

  Widget _googleMap(
    BuildContext context,
    Map<String, BitmapDescriptor> labels,
    Map<String, _MarkerPose> poses,
  ) {
    _MarkerPose pose(AppMapMarker m) =>
        poses[_markerId(m)] ?? _MarkerPose(m.point, m.rotation);
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _center,
        zoom: AppConstants.mapStreetZoom,
      ),
      padding: widget.padding + EdgeInsets.only(top: _labelRoom.top),
      // Only the app's own markers: never Google's blue location dot.
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      markers: {
        for (final m in widget.markers)
          Marker(
            markerId: MarkerId(_mapMarkerId(m)),
            position: _latLng(pose(m).point),
            rotation: pose(m).rotation ?? 0,
            flat: pose(m).rotation != null,
            icon: _icons[m.type]!,
            anchor: m.type == AppMapMarkerType.location
                ? _bottomAnchor
                : _centreAnchor,
          ),
        // Chips above their markers; display only (a tap does nothing).
        for (final m in widget.markers)
          if (labels[_labelKey(m)] case final icon?)
            Marker(
              markerId: MarkerId('${_mapMarkerId(m)}_label'),
              position: _latLng(pose(m).point),
              icon: icon,
              anchor: _bottomAnchor,
              consumeTapEvents: true,
              zIndexInt: 1,
            ),
      },
      polylines: _lines(context.colors.inverseSurface),
      onMapCreated: (controller) {
        _controller = controller;
        // First fit is instant: the map opens on its content, no fly-in.
        unawaited(_fitContent(animate: false));
      },
      onCameraMoveStarted: widget.onCameraMoveStarted,
      onCameraMove: _onCameraMove,
      onCameraIdle: _onCameraIdle,
    );
  }
}
