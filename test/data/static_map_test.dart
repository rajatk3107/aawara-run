import 'dart:convert';
import 'dart:typed_data';

import 'package:aawara_run/data/maps/static_map.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // A ~1.5 km loop near Bengaluru.
  const route = [
    (12.9700, 77.5900),
    (12.9800, 77.5900),
    (12.9800, 77.6000),
    (12.9700, 77.6000),
    (12.9700, 77.5900),
  ];

  late List<String> fetched;
  StaticMapRenderer renderer({Set<String> failing = const {}}) {
    fetched = [];
    return StaticMapRenderer((url) async {
      fetched.add(url);
      return failing.any(url.contains) ? null : Uint8List.fromList(_png);
    });
  }

  test('the image is the card size times the pixel ratio', () async {
    final map = await renderer().render(
      route,
      size: const Size(300, 200),
      source: TileSource.osm,
      pixelRatio: 2,
      padding: const EdgeInsets.all(20),
    );
    expect(map, isNotNull);
    expect(map!.image.width, 600);
    expect(map.image.height, 400);
    expect(map.attribution, TileSource.osm.attribution);
  });

  test('the route fits inside the padded box and touches one side', () async {
    const size = Size(300, 500);
    const pad = EdgeInsets.all(30);
    final map = (await renderer().render(
      route,
      size: size,
      source: TileSource.osm,
      padding: pad,
    ))!;
    final pts = [for (final (lat, lon) in route) map.project(lat, lon)];
    for (final o in pts) {
      expect(
        o.dx,
        inInclusiveRange(pad.left - 0.5, size.width - pad.right + 0.5),
      );
      expect(
        o.dy,
        inInclusiveRange(pad.top - 0.5, size.height - pad.bottom + 0.5),
      );
    }
    final xs = pts.map((o) => o.dx), ys = pts.map((o) => o.dy);
    final width =
        xs.reduce((a, b) => a > b ? a : b) - xs.reduce((a, b) => a < b ? a : b);
    final height =
        ys.reduce((a, b) => a > b ? a : b) - ys.reduce((a, b) => a < b ? a : b);
    // Width-limited: it spans the padded width.
    expect(width, closeTo(size.width - pad.horizontal, 1));
    // Square in ground distance, so nearly square on the map at 13°N.
    expect(height / width, closeTo(1.0, 0.05));
  });

  test('every covering tile is fetched once, labels after the base', () async {
    await renderer().render(
      route,
      size: const Size(360, 640),
      source: TileSource.esriDark,
    );
    expect(fetched.toSet(), hasLength(fetched.length));
    final firstLabel = fetched.indexWhere((u) => u.contains('Reference'));
    expect(firstLabel, greaterThan(0));
    expect(
      fetched.skip(firstLabel).every((u) => u.contains('Reference')),
      isTrue,
    );
    expect(
      fetched.take(firstLabel).every((u) => u.contains('Gray_Base')),
      isTrue,
    );
  });

  test('one failed tile gives no map at all', () async {
    final r = renderer(failing: {'/16/'});
    final map = await r.render(
      route,
      size: const Size(360, 640),
      source: TileSource.esriLight,
    );
    expect(map, isNull);
  });

  test(
    'a tiny route never asks for tiles beyond the source max zoom',
    () async {
      await renderer().render(
        const [(12.97, 77.59), (12.97001, 77.59001)],
        size: const Size(360, 640),
        source: TileSource.esriLight,
      );
      expect(fetched, isNotEmpty);
      expect(fetched.every((u) => u.contains('/tile/16/')), isTrue);
    },
  );

  test('fewer than two points gives no map', () async {
    expect(
      await renderer().render(
        const [(12.97, 77.59)],
        size: const Size(360, 640),
        source: TileSource.osm,
      ),
      isNull,
    );
  });
}
