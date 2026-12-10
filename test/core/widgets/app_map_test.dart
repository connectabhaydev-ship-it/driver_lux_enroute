import 'dart:async';

import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
// Already resolved through google_maps_flutter; only this fake needs it.
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

/// A map with no native view: records camera moves and marker updates.
class _FakeMaps extends GoogleMapsFlutterPlatform {
  int cameraMoves = 0;
  final List<MarkerUpdates> markerUpdates = [];
  final List<PolylineUpdates> polylineUpdates = [];
  final Set<int> _created = {};

  @override
  Future<void> init(int mapId) async {}

  @override
  Widget buildViewWithConfiguration(
    int creationId,
    PlatformViewCreatedCallback onPlatformViewCreated, {
    required MapWidgetConfiguration widgetConfiguration,
    MapConfiguration mapConfiguration = const MapConfiguration(),
    MapObjects mapObjects = const MapObjects(),
  }) {
    // Built on every rebuild; the native view is created once.
    if (_created.add(creationId)) {
      scheduleMicrotask(() => onPlatformViewCreated(creationId));
    }
    return const SizedBox.expand();
  }

  @override
  Future<void> updateMapConfiguration(
    MapConfiguration configuration, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateMarkers(
    MarkerUpdates markerUpdates, {
    required int mapId,
  }) async => this.markerUpdates.add(markerUpdates);

  @override
  Future<void> updatePolylines(
    PolylineUpdates polylineUpdates, {
    required int mapId,
  }) async => this.polylineUpdates.add(polylineUpdates);

  @override
  Future<void> updatePolygons(PolygonUpdates u, {required int mapId}) async {}

  @override
  Future<void> updateCircles(CircleUpdates u, {required int mapId}) async {}

  @override
  Future<void> updateHeatmaps(HeatmapUpdates u, {required int mapId}) async {}

  @override
  Future<void> updateClusterManagers(
    ClusterManagerUpdates u, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateGroundOverlays(
    GroundOverlayUpdates u, {
    required int mapId,
  }) async {}

  @override
  Future<void> updateTileOverlays({
    required Set<TileOverlay> newTileOverlays,
    required int mapId,
  }) async {}

  @override
  Future<void> animateCamera(CameraUpdate u, {required int mapId}) async =>
      cameraMoves++;

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate u,
    CameraUpdateAnimationConfiguration c, {
    required int mapId,
  }) async => cameraMoves++;

  @override
  Future<void> moveCamera(CameraUpdate u, {required int mapId}) async =>
      cameraMoves++;

  @override
  void dispose({required int mapId}) {}

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerTapEvent> onMarkerTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<InfoWindowTapEvent> onInfoWindowTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragStartEvent> onMarkerDragStart({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragEvent> onMarkerDrag({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MarkerDragEndEvent> onMarkerDragEnd({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PolylineTapEvent> onPolylineTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PolygonTapEvent> onPolygonTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CircleTapEvent> onCircleTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<PointOfInterestTapEvent> onPointOfInterestTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<MapTapEvent> onTap({required int mapId}) => const Stream.empty();
  @override
  Stream<MapLongPressEvent> onLongPress({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<ClusterTapEvent> onClusterTap({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<GroundOverlayTapEvent> onGroundOverlayTap({required int mapId}) =>
      const Stream.empty();
}

const _pickup = GeoPoint(30.01, 76);
const _dropOff = GeoPoint(30.03, 76);

Widget _map(GeoPoint car, {List<GeoPoint> route = const [_pickup, _dropOff]}) =>
    MaterialApp(
      theme: AppLightTheme.theme,
      home: Scaffold(
        body: AppMap(
          markers: [
            const AppMapMarker(point: _pickup, type: AppMapMarkerType.pickup),
            const AppMapMarker(point: _dropOff, type: AppMapMarkerType.dropOff),
            AppMapMarker(
              point: car,
              type: AppMapMarkerType.driver,
              motion: AppMapMarkerMotion.follow,
            ),
          ],
          route: route,
        ),
      ),
    );

void main() {
  late _FakeMaps maps;

  setUp(() => GoogleMapsFlutterPlatform.instance = maps = _FakeMaps());

  testWidgets('only the car moving never moves the camera; the glide '
      'ticker stops when the car arrives', (tester) async {
    await tester.pumpWidget(_map(const GeoPoint(30, 76)));
    await tester.pump();
    final fitted = maps.cameraMoves;
    expect(fitted, greaterThan(0), reason: 'first fit on map created');

    for (final lat in [30.0005, 30.001, 30.0015]) {
      await tester.pump(AppMotion.mapMarkerFollowMax ~/ 2);
      await tester.pumpWidget(_map(GeoPoint(lat, 76)));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    }
    expect(maps.cameraMoves, fitted);

    // The glide ends (capped at mapMarkerFollowMax) and the ticker stops.
    await tester.pump(AppMotion.mapMarkerFollowMax);
    await tester.pump(AppMotion.mapMarkerFrame);
    expect(tester.binding.transientCallbackCount, 0);
    expect(maps.cameraMoves, fitted);
  });

  testWidgets('a new route end refits the camera', (tester) async {
    await tester.pumpWidget(_map(const GeoPoint(30, 76)));
    await tester.pump();
    final fitted = maps.cameraMoves;

    await tester.pumpWidget(
      _map(const GeoPoint(30, 76), route: const [_pickup, _dropOff, _pickup]),
    );
    await tester.pump();
    expect(maps.cameraMoves, fitted + 1);
  });

  testWidgets('glide frames repaint at about 10 FPS, not every vsync', (
    tester,
  ) async {
    await tester.pumpWidget(_map(const GeoPoint(30, 76)));
    await tester.pump();
    await tester.pump(AppMotion.mapMarkerFollowMax);
    await tester.pumpWidget(_map(const GeoPoint(30.001, 76)));
    final before = maps.markerUpdates.length;
    // 30 vsync frames of 16 ms ≈ 480 ms → about 5 glide repaints.
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    // Updates that actually move a marker (rebuilds send empty diffs).
    final repaints = maps.markerUpdates
        .skip(before)
        .where((u) => u.markersToChange.isNotEmpty)
        .length;
    expect(repaints, inInclusiveRange(3, 6));
  });
}
