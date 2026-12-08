import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../generated/assets.gen.dart';
import '../../constants/constants.dart';
import '../../design_system/design_system.dart';
import '../../extensions/context_extensions.dart';
import '../../services/location_service/geo_point.dart';
import '../../services/logger_service/logger_service.dart';
import 'map_focus_button.dart';
import 'map_label_bitmap.dart';

/// What an [AppMapMarker] marks; picks its icon.
enum AppMapMarkerType {
  /// Yellow ring.
  pickup,

  /// Black dot.
  dropOff,

  /// Yellow pin (the user's position); its tip sits on the point.
  location,
}

/// A marker on [AppMap].
@immutable
class AppMapMarker {
  const AppMapMarker({required this.point, required this.type, this.label});

  final GeoPoint point;
  final AppMapMarkerType type;

  /// Small chip shown above the marker, always open; none when null.
  final String? label;

  @override
  bool operator ==(Object other) =>
      other is AppMapMarker &&
      other.point == point &&
      other.type == type &&
      other.label == label;

  @override
  int get hashCode => Object.hash(point, type, label);
}

/// The app's map (Google Maps). Shows [markers] and a [route] line and keeps
/// them in view; reports camera moves for a centre-pin picker. Takes and
/// returns [GeoPoint]s, so features never touch the maps package.
///
/// ```dart
/// AppMap(markers: [AppMapMarker(point: p, type: AppMapMarkerType.pickup)], route: path)
/// AppMap(initialTarget: here, onCameraIdle: cubit.cameraIdle) // pin picker
/// AppMap(markers: …, onFocus: cubit.focus) // with the focus button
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

  /// Camera stopped: the point now under the map centre.
  final ValueChanged<GeoPoint>? onCameraIdle;

  /// Shows the [MapFocusButton]; a tap asks for the user's position
  /// (null when unavailable) and centres the map on it.
  final Future<GeoPoint?> Function()? onFocus;

  @override
  State<AppMap> createState() => AppMapState();
}

/// Public so a screen that places its own [MapFocusButton] (e.g. above a
/// moving sheet) can call [focusOn] through a `GlobalKey<AppMapState>`.
class AppMapState extends State<AppMap> {
  GoogleMapController? _controller;
  late LatLng _center = _latLng(
    widget.initialTarget ??
        (widget.markers.isEmpty
            ? AppConstants.defaultMapCenter
            : widget.markers.first.point),
  );

  static final _icons = {
    AppMapMarkerType.pickup: AssetMapBitmap(
      Assets.images.pickupMarker.path,
      width: AppSizes.mapMarker,
    ),
    AppMapMarkerType.dropOff: AssetMapBitmap(
      Assets.images.dropOffMarker.path,
      width: AppSizes.mapMarker,
    ),
    AppMapMarkerType.location: AssetMapBitmap(
      Assets.images.locationMarker.path,
      height: AppSizes.mapMarker,
    ),
  };

  /// Dots are centred on their point; the pin's tip sits on it.
  static const _centreAnchor = Offset(0.5, 0.5);
  static const _bottomAnchor = Offset(0.5, 1);

  /// Label chips drawn so far, by [_labelKey]; redrawn on a theme change.
  final _labels = ValueNotifier<Map<String, BitmapDescriptor>>(const {});

  static String _labelKey(AppMapMarker m) => '${m.type.name}|${m.label}';

  /// How far above its point a marker's image reaches.
  static double _markerTop(AppMapMarkerType type) =>
      type == AppMapMarkerType.location
      ? AppSizes.mapMarker
      : AppSizes.mapMarker / 2;

  /// Extra map padding so a fitted camera keeps the label chips (which
  /// reach above and beside their markers) inside the map.
  EdgeInsets _labelRoom = EdgeInsets.zero;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _labelRoom = _measureLabelRoom();
    _labels.value = const {};
    unawaited(_drawLabels());
  }

  TextStyle? get _labelStyle =>
      context.text.labelSmall?.copyWith(color: context.colors.onSurface);

  /// How far the widest / tallest chip pokes past the bounds padding.
  EdgeInsets _measureLabelRoom() {
    final style = _labelStyle;
    if (style == null) return EdgeInsets.zero;
    final textScaler = MediaQuery.textScalerOf(context);
    var (top, side) = (0.0, 0.0);
    for (final m in widget.markers) {
      final label = m.label;
      if (label == null) continue;
      final size = MapLabelBitmap.measure(
        text: label,
        style: style,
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
      final label = m.label;
      final key = _labelKey(m);
      if (label == null || _labels.value.containsKey(key)) continue;
      final icon = await MapLabelBitmap.render(
        text: label,
        style: style,
        background: colors.surface,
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
        !_sameList(oldWidget.markers, widget.markers) ||
        !_sameList(oldWidget.route, widget.route);
    if (!_sameList(oldWidget.markers, widget.markers)) {
      _labelRoom = _measureLabelRoom();
      unawaited(_drawLabels());
    }
    if (moved) unawaited(_fitContent());
  }

  static bool _sameList<T>(List<T> a, List<T> b) =>
      a.length == b.length &&
      Iterable<int>.generate(a.length).every((i) => a[i] == b[i]);

  @override
  void dispose() {
    _controller?.dispose();
    _labels.dispose();
    super.dispose();
  }

  /// Zooms to the route (or the markers). Camera moves can fail before the
  /// map is laid out (e.g. bounds on a zero-size map), so a failure is logged
  /// and the map keeps its initial position instead of crashing.
  Future<void> _fitContent({bool animate = true}) async {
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

  /// Centres the map on the point [locate] returns (null: stays put).
  Future<void> focusOn(Future<GeoPoint?> Function() locate) async {
    final point = await locate();
    final controller = _controller;
    if (point == null || controller == null || !mounted) return;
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

  /// One place centres at street zoom (bounds of a single place would zoom
  /// in all the way); more places fit their bounds.
  Future<void> _moveToContent({required bool animate}) async {
    final controller = _controller;
    final points = widget.route.isNotEmpty
        ? widget.route
        : [for (final m in widget.markers) m.point];
    if (controller == null || points.isEmpty) return;
    final move = animate ? controller.animateCamera : controller.moveCamera;
    if (points.toSet().length == 1) {
      await move(
        CameraUpdate.newLatLngZoom(
          _latLng(points.first),
          AppConstants.mapStreetZoom,
        ),
      );
      return;
    }
    final lats = points.map((p) => p.latitude);
    final lngs = points.map((p) => p.longitude);
    await move(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            lats.reduce((a, b) => a < b ? a : b),
            lngs.reduce((a, b) => a < b ? a : b),
          ),
          northeast: LatLng(
            lats.reduce((a, b) => a > b ? a : b),
            lngs.reduce((a, b) => a > b ? a : b),
          ),
        ),
        _fitPadding,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final map = _map(context);
    if (widget.onFocus == null) return map;
    // Kept clear of the overlays the map is padded for.
    return Stack(
      children: [
        Positioned.fill(child: map),
        Positioned(
          // Same inset as the floating back buttons.
          right: widget.padding.right + AppSpacing.screenHorizontal,
          bottom: widget.padding.bottom + AppSpacing.lg,
          child: MapFocusButton(
            onTap: () => unawaited(focusOn(widget.onFocus!)),
          ),
        ),
      ],
    );
  }

  Widget _map(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: _labels,
      builder: (context, labels, _) => _googleMap(context, labels),
    );
  }

  Widget _googleMap(
    BuildContext context,
    Map<String, BitmapDescriptor> labels,
  ) {
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: _center,
        zoom: AppConstants.mapStreetZoom,
      ),
      padding: widget.padding + _labelRoom,
      // Only the app's own markers: never Google's blue location dot.
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      markers: {
        for (final m in widget.markers)
          Marker(
            markerId: MarkerId(m.type.name),
            position: _latLng(m.point),
            icon: _icons[m.type]!,
            anchor: m.type == AppMapMarkerType.location
                ? _bottomAnchor
                : _centreAnchor,
          ),
        // Chips above their markers; display only (a tap does nothing).
        for (final m in widget.markers)
          if (labels[_labelKey(m)] case final icon?)
            Marker(
              markerId: MarkerId('${m.type.name}_label'),
              position: _latLng(m.point),
              icon: icon,
              anchor: _bottomAnchor,
              consumeTapEvents: true,
              zIndexInt: 1,
            ),
      },
      polylines: {
        if (widget.route.length > 1)
          Polyline(
            polylineId: const PolylineId('route'),
            points: [for (final p in widget.route) _latLng(p)],
            color: context.colors.inverseSurface,
            width: AppSizes.mapRouteWidth,
          ),
      },
      onMapCreated: (controller) {
        _controller = controller;
        // First fit is instant: the map opens on its content, no fly-in.
        unawaited(_fitContent(animate: false));
      },
      onCameraMoveStarted: widget.onCameraMoveStarted,
      onCameraMove: (position) => _center = position.target,
      onCameraIdle: () => widget.onCameraIdle?.call(
        GeoPoint(_center.latitude, _center.longitude),
      ),
    );
  }
}
