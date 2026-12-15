import 'dart:async';

import 'package:driver_lux_enroute/core/constants/constants.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/localization/localization.dart';
import 'package:driver_lux_enroute/core/services/location_service/geo_point.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' show GoogleMap;
// Already resolved through google_maps_flutter; only this fake needs it.
// ignore: depend_on_referenced_packages
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:material_ui/material_ui.dart';

/// A map with no native view: records camera moves and marker updates.
class _FakeMaps extends GoogleMapsFlutterPlatform {
  int cameraMoves = 0;
  CameraUpdate? lastMove;
  final List<MarkerUpdates> markerUpdates = [];
  final List<PolylineUpdates> polylineUpdates = [];
  final Set<int> _created = {};
  final _cameraMove = StreamController<CameraMoveEvent>.broadcast();
  final _cameraIdle = StreamController<CameraIdleEvent>.broadcast();

  /// The native camera moves (by a gesture or the app) and stops.
  void reportCameraMove() {
    final mapId = _created.last;
    _cameraMove.add(
      CameraMoveEvent(mapId, const CameraPosition(target: LatLng(31, 77))),
    );
    _cameraIdle.add(CameraIdleEvent(mapId));
  }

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
      _moved(u);

  @override
  Future<void> animateCameraWithConfiguration(
    CameraUpdate u,
    CameraUpdateAnimationConfiguration c, {
    required int mapId,
  }) async => _moved(u);

  @override
  Future<void> moveCamera(CameraUpdate u, {required int mapId}) async =>
      _moved(u);

  void _moved(CameraUpdate update) {
    cameraMoves++;
    lastMove = update;
  }

  @override
  void dispose({required int mapId}) {}

  @override
  Stream<CameraMoveStartedEvent> onCameraMoveStarted({required int mapId}) =>
      const Stream.empty();
  @override
  Stream<CameraMoveEvent> onCameraMove({required int mapId}) =>
      _cameraMove.stream.where((e) => e.mapId == mapId);
  @override
  Stream<CameraIdleEvent> onCameraIdle({required int mapId}) =>
      _cameraIdle.stream.where((e) => e.mapId == mapId);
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
      localizationsDelegates: AppLocalizations.localizationsDelegates,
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

  test('the camera fits the route, the pins and the driver', () {
    const driver = GeoPoint(29.9, 75.9);
    const onRoute = GeoPoint(30.02, 76.05);
    const markers = [
      AppMapMarker(point: _pickup, type: AppMapMarkerType.pickup),
      AppMapMarker(point: _dropOff, type: AppMapMarkerType.dropOff),
      AppMapMarker(point: driver, type: AppMapMarkerType.driver),
    ];
    expect(
      AppMap.fitPoints(markers, const [_pickup, onRoute, _dropOff]),
      containsAll(const [_pickup, _dropOff, driver, onRoute]),
    );
    expect(AppMap.fitPoints(markers, const []), [_pickup, _dropOff, driver]);
  });

  /// Shows [markers] and [route], re-centers and returns the camera move.
  Future<CameraUpdate?> recenter(
    WidgetTester tester,
    List<AppMapMarker> markers, {
    List<GeoPoint> route = const [],
  }) async {
    final key = GlobalKey<AppMapState>();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: AppMap(key: key, markers: markers, route: route),
        ),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
    await key.currentState!.recenter();
    return maps.lastMove;
  }

  testWidgets('recenter shows the route and a car off it', (tester) async {
    final move = await recenter(
      tester,
      const [
        AppMapMarker(point: _pickup, type: AppMapMarkerType.pickup),
        AppMapMarker(
          point: GeoPoint(29.9, 75.9),
          type: AppMapMarkerType.driver,
          motion: AppMapMarkerMotion.follow,
        ),
      ],
      route: const [_pickup, _dropOff],
    );
    expect(
      (move! as CameraUpdateNewLatLngBounds).bounds,
      LatLngBounds(
        southwest: const LatLng(29.9, 75.9),
        northeast: const LatLng(30.03, 76),
      ),
    );
  });

  testWidgets('recenter on one pin, or the car beside it, keeps street zoom', (
    tester,
  ) async {
    const pin = AppMapMarker(point: _pickup, type: AppMapMarkerType.location);
    const car = AppMapMarker(
      point: GeoPoint(30.0101, 76),
      type: AppMapMarkerType.driver,
      motion: AppMapMarkerMotion.settle,
    );
    for (final markers in [
      [pin],
      [pin, car],
    ]) {
      final move = await recenter(tester, markers);
      expect(
        (move! as CameraUpdateNewLatLngZoom).zoom,
        AppConstants.mapStreetZoom,
      );
    }
  });

  Future<void> showMap(WidgetTester tester, AppMap map) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: map),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
  }

  const pickupPin = AppMapMarker(point: _pickup, type: AppMapMarkerType.pickup);

  testWidgets('refit button shows by default and fits the content on tap', (
    tester,
  ) async {
    await showMap(
      tester,
      const AppMap(markers: [pickupPin], route: [_pickup, _dropOff]),
    );
    await tester.tap(find.byKey(CommonWidgetKeys.mapFocusButton));
    await tester.pump();
    expect(maps.lastMove, isA<CameraUpdateNewLatLngBounds>());
  });

  testWidgets('showRecenter: false hides the refit button', (tester) async {
    await showMap(
      tester,
      const AppMap(markers: [pickupPin], showRecenter: false),
    );
    expect(find.byType(MapFocusButton), findsNothing);
  });

  testWidgets('with no pins, refit returns to the start', (tester) async {
    await showMap(tester, const AppMap(initialTarget: _dropOff));
    await tester.tap(find.byKey(CommonWidgetKeys.mapFocusButton));
    await tester.pump();
    final move = maps.lastMove! as CameraUpdateNewLatLngZoom;
    expect(move.latLng, const LatLng(30.03, 76));
    expect(move.zoom, AppConstants.mapStreetZoom);
  });

  testWidgets('no refit button while there is nothing to refit; pins '
      'arriving add it on the same map', (tester) async {
    await showMap(tester, const AppMap());
    expect(find.byType(MapFocusButton), findsNothing);
    final map = tester.state(find.byType(GoogleMap));
    await showMap(tester, const AppMap(markers: [pickupPin]));
    expect(find.byType(MapFocusButton), findsOneWidget);
    expect(tester.state(find.byType(GoogleMap)), same(map));
  });

  testWidgets('refit sits above the my-location button, each with its key', (
    tester,
  ) async {
    await showMap(
      tester,
      AppMap(markers: const [pickupPin], onFocus: () async => _dropOff),
    );
    final refit = find.byKey(CommonWidgetKeys.mapRecenterButton);
    final focus = find.byKey(CommonWidgetKeys.mapFocusButton);
    expect(
      tester.getBottomLeft(refit).dy,
      lessThan(tester.getTopLeft(focus).dy),
    );
    LatLng target() => (maps.lastMove! as CameraUpdateNewLatLngZoom).latLng;
    await tester.tap(refit);
    await tester.pump();
    expect(target(), const LatLng(30.01, 76));
    await tester.tap(focus);
    await tester.pump();
    expect(target(), const LatLng(30.03, 76));
  });

  group('auto refit', skip: !AppConstants.mapAutoRefit, () {
    const delay = AppMotion.mapAutoRefitDelay;
    const map = AppMap(markers: [pickupPin], route: [_pickup, _dropOff]);

    /// The user drags the map: touch, camera move, release.
    Future<void> pan(WidgetTester tester) async {
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(GoogleMap)),
      );
      maps.reportCameraMove();
      await tester.pump();
      await finger.up();
      await tester.pump();
    }

    testWidgets('a map moved away fits again once, after the delay', (
      tester,
    ) async {
      await showMap(tester, map);
      await pan(tester);
      await tester.pump(delay ~/ 2);
      expect(maps.lastMove, isNull);
      await tester.pump(delay ~/ 2);
      await tester.pump();
      expect(maps.lastMove, isA<CameraUpdateNewLatLngBounds>());

      // The refit's own camera move doesn't start another wait.
      maps
        ..lastMove = null
        ..reportCameraMove();
      await tester.pump();
      await tester.pump(delay * 2);
      await tester.pump();
      expect(maps.lastMove, isNull);
    });

    testWidgets('touching the map again restarts the wait', (tester) async {
      await showMap(tester, map);
      await pan(tester);
      await tester.pump(delay ~/ 2);
      final finger = await tester.startGesture(
        tester.getCenter(find.byType(GoogleMap)),
      );
      await tester.pump(delay * 2);
      expect(maps.lastMove, isNull, reason: 'a finger is on the map');
      await finger.up();
      await tester.pump(delay ~/ 2);
      expect(maps.lastMove, isNull);
      await tester.pump(delay ~/ 2);
      await tester.pump();
      expect(maps.lastMove, isNotNull);
    });

    testWidgets('a tap that moves nothing, or a manual refit, leaves no '
        'refit due', (tester) async {
      await showMap(tester, map);
      await tester.tapAt(tester.getCenter(find.byType(GoogleMap)));
      await tester.pump(delay);
      await tester.pump();
      expect(maps.lastMove, isNull);

      await pan(tester);
      await tester.tap(find.byKey(CommonWidgetKeys.mapFocusButton));
      await tester.pump();
      maps.lastMove = null;
      await tester.pump(delay);
      await tester.pump();
      expect(maps.lastMove, isNull);
    });

    testWidgets('waits for the app to be back on screen', (tester) async {
      await showMap(tester, map);
      await pan(tester);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(delay * 2);
      expect(maps.lastMove, isNull);
      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(delay);
      await tester.pump();
      expect(maps.lastMove, isNotNull);
    });

    testWidgets('never on a pin picker', (tester) async {
      await showMap(
        tester,
        AppMap(initialTarget: _pickup, onCameraIdle: (_) {}),
      );
      await pan(tester);
      await tester.pump(delay * 2);
      await tester.pump();
      expect(maps.lastMove, isNull);
    });
  });

  testWidgets('a small map with labelled pins keeps a padding it can hold', (
    tester,
  ) async {
    final key = GlobalKey<AppMapState>();
    const width = 320.0;
    const height = 160.0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              height: height,
              child: AppMap(
                key: key,
                markers: const [
                  AppMapMarker(
                    point: _pickup,
                    type: AppMapMarkerType.pickup,
                    label: 'Pickup',
                    detail: 'A long street address that makes a wide chip',
                  ),
                  AppMapMarker(
                    point: _dropOff,
                    type: AppMapMarkerType.dropOff,
                    label: 'Drop-off',
                    detail: 'Another long street address for the chip',
                  ),
                ],
                route: const [_pickup, _dropOff],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    maps.lastMove = null;
    await key.currentState!.recenter();
    final move = maps.lastMove! as CameraUpdateNewLatLngBounds;
    // Both sides together leave at least half the short side for content.
    expect(move.padding * 2, lessThanOrEqualTo(height / 2));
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

  // One instance: a new theme would animate and redraw the label chips.
  final theme = AppLightTheme.theme;

  Future<Set<Marker>> show(WidgetTester tester, AppMapMarker marker) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: AppMap(markers: [marker])),
      ),
    );
    Set<Marker> markers() =>
        tester.widget<GoogleMap>(find.byType(GoogleMap)).markers;
    // A label chip is drawn as a real image (several steps), outside the
    // fake clock.
    final expected = marker.label == null ? 1 : 2;
    for (var i = 0; i < 50 && markers().length < expected; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
    return markers();
  }

  testWidgets('a moved pin and its label are new markers at the new point', (
    tester,
  ) async {
    AppMapMarker pin(GeoPoint point) => AppMapMarker(
      point: point,
      type: AppMapMarkerType.pickup,
      label: 'Pickup',
    );
    final before = await show(tester, pin(_pickup));
    final same = await show(tester, pin(_pickup));
    final after = await show(tester, pin(_dropOff));
    Set<MarkerId> ids(Set<Marker> markers) => {
      for (final m in markers) m.markerId,
    };

    expect(before, hasLength(2), reason: 'the pin and its label');
    expect(ids(same), ids(before));
    expect(after, hasLength(2));
    expect(ids(after).intersection(ids(before)), isEmpty);
    for (final m in after) {
      expect(m.position, LatLng(_dropOff.latitude, _dropOff.longitude));
    }
  });

  testWidgets('a moving car keeps its marker, also when it stops', (
    tester,
  ) async {
    AppMapMarker car(GeoPoint point, AppMapMarkerMotion motion) => AppMapMarker(
      point: point,
      type: AppMapMarkerType.driver,
      motion: motion,
    );
    final before = await show(tester, car(_pickup, AppMapMarkerMotion.follow));
    final moved = await show(tester, car(_dropOff, AppMapMarkerMotion.follow));
    final stopped = await show(tester, car(_pickup, AppMapMarkerMotion.settle));
    expect(moved.single.markerId, before.single.markerId);
    expect(stopped.single.markerId, before.single.markerId);
  });
}
