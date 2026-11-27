import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:aawara_run/presentation/widgets/route_map.dart';
import 'package:aawara_run/presentation/widgets/route_map_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engines/track_test.dart' show buildTrack;
import '../support/sim_route.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);

  group('RouteMapView fallback', () {
    testWidgets('renders the offline renderer with no points', (tester) async {
      await tester.pumpWidget(
        wrap(const RouteMapView(points: [], height: 200)),
      );
      await tester.pump();

      expect(find.byType(RouteMap), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
    });

    testWidgets('renders the offline renderer with a single point', (
      tester,
    ) async {
      final track = buildTrack(sim.straight(meters: 1));
      await tester.pumpWidget(
        wrap(RouteMapView(points: track.points.take(1).toList(), height: 200)),
      );
      await tester.pump();

      expect(find.byType(RouteMap), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
    });

    testWidgets('renders a tile map once there is a real track', (
      tester,
    ) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(RouteMapView(points: track.points, height: 200)),
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byType(RouteMap), findsNothing);
    });

    testWidgets('uses the requested tile source', (tester) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(
          RouteMapView(
            points: track.points,
            height: 200,
            source: TileSource.openTopo,
          ),
        ),
      );
      await tester.pump();

      final layer = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(layer.urlTemplate, TileSource.openTopo.urlTemplate);
    });

    testWidgets('a source with labels draws the labels above the base', (
      tester,
    ) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(
          RouteMapView(
            points: track.points,
            height: 200,
            source: TileSource.esriDark,
          ),
        ),
      );
      await tester.pump();
      final layers = tester
          .widgetList<TileLayer>(find.byType(TileLayer))
          .toList();
      expect(layers.map((l) => l.urlTemplate), [
        TileSource.esriDark.urlTemplate,
        TileSource.esriDark.labelsUrlTemplate,
      ]);
    });

    testWidgets('offline maps use the drawn renderer', (tester) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(RouteMapView(points: track.points, height: 200, offline: true)),
      );
      await tester.pump();
      expect(find.byType(RouteMap), findsOneWidget);
      expect(find.byType(FlutterMap), findsNothing);
    });

    testWidgets('non-interactive maps disable gestures', (tester) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(
          RouteMapView(points: track.points, height: 200, interactive: false),
        ),
      );
      await tester.pump();

      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      expect(map.options.interactionOptions.flags, InteractiveFlag.none);
    });

    testWidgets('interactive maps allow drag but not rotation', (tester) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(RouteMapView(points: track.points, height: 200)),
      );
      await tester.pump();

      final map = tester.widget<FlutterMap>(find.byType(FlutterMap));
      final flags = map.options.interactionOptions.flags;
      expect(flags & InteractiveFlag.drag, isNonZero);
      expect(flags & InteractiveFlag.rotate, 0);
    });

    testWidgets('draws a glow pass and a narrower core line', (tester) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(RouteMapView(points: track.points, height: 200)),
      );
      await tester.pump();

      final layer = tester.widget<PolylineLayer>(find.byType(PolylineLayer));
      expect(layer.polylines.length, 2);
      expect(
        layer.polylines[1].strokeWidth,
        lessThan(layer.polylines[0].strokeWidth),
      );
    });

    testWidgets('places start and finish markers', (tester) async {
      final track = buildTrack(sim.straight(meters: 300));
      await tester.pumpWidget(
        wrap(RouteMapView(points: track.points, height: 200)),
      );
      await tester.pump();

      final layer = tester.widget<MarkerLayer>(find.byType(MarkerLayer));
      expect(layer.markers.length, 2);
      expect(
        layer.markers.first.point.latitude,
        closeTo(track.points.first.lat, 1e-6),
      );
      expect(
        layer.markers.last.point.latitude,
        closeTo(track.points.last.lat, 1e-6),
      );
    });
  });

  testWidgets('the map credit fits a small preview without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    final track = buildTrack(sim.straight(meters: 300));
    await tester.pumpWidget(
      wrap(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: RouteMapView(
            points: track.points,
            height: 150,
            source: TileSource.openTopo,
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('map-attribution')), findsOneWidget);
  });
}
