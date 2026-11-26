import 'package:aawara_run/data/maps/tile_prefetcher.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Tile coordinate math', () {
    // The prefetcher's tile enumeration is pure math, so it can be verified
    // without a cache or a network.
    test('a small radius produces a bounded tile set', () {
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 500,
        minZoom: 14,
        maxZoom: 16,
      );
      expect(tiles, isNotEmpty);
      expect(tiles.length, lessThan(TilePrefetcher.maxTiles));
    });

    test('a larger radius produces more tiles', () {
      final small = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 500,
        minZoom: 15,
        maxZoom: 15,
      );
      final large = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 2000,
        minZoom: 15,
        maxZoom: 15,
      );
      expect(large.length, greaterThan(small.length));
    });

    test('every zoom level in range is represented', () {
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 800,
        minZoom: 13,
        maxZoom: 16,
      );
      final zooms = tiles.map((t) => t.z).toSet();
      expect(zooms, {13, 14, 15, 16});
    });

    test('tile coordinates stay inside the valid range for the zoom', () {
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 1500,
        minZoom: 13,
        maxZoom: 16,
      );
      for (final t in tiles) {
        final n = 1 << t.z;
        expect(t.x, inInclusiveRange(0, n - 1));
        expect(t.y, inInclusiveRange(0, n - 1));
      }
    });

    test('the hard cap is respected for an absurd radius', () {
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 500000,
        minZoom: 10,
        maxZoom: 18,
      );
      expect(tiles.length, TilePrefetcher.maxTiles);
    });

    test('no duplicate tiles are emitted', () {
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 1200,
        minZoom: 13,
        maxZoom: 16,
      );
      final keys = tiles.map((t) => '${t.z}/${t.x}/${t.y}').toSet();
      expect(keys.length, tiles.length);
    });

    test('the centre tile is included at every zoom', () {
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 300,
        minZoom: 14,
        maxZoom: 16,
      );
      // Bangalore at z14 is around x=11722, y=7596.
      final z14 = tiles.where((t) => t.z == 14).toList();
      expect(z14, isNotEmpty);
      expect(z14.any((t) => t.x == 11723 && t.y == 7596), isTrue);
    });

    test('equator and high latitude both enumerate without error', () {
      for (final lat in [0.0, 60.0, -33.9]) {
        final tiles = TilePrefetcher.tilesForAreaStatic(
          lat: lat,
          lon: 0,
          radiusMeters: 500,
          minZoom: 14,
          maxZoom: 15,
        );
        expect(tiles, isNotEmpty, reason: 'lat=$lat');
      }
    });
  });

  group('Prefetch progress', () {
    test('fraction is zero for an empty set', () {
      const p = PrefetchProgress(done: 0, total: 0, failed: 0, bytes: 0);
      expect(p.fraction, 0);
      expect(p.isComplete, isTrue);
    });

    test('fraction tracks completion', () {
      const p = PrefetchProgress(done: 25, total: 100, failed: 2, bytes: 900);
      expect(p.fraction, 0.25);
      expect(p.isComplete, isFalse);
    });

    test('isComplete when done reaches total', () {
      const p = PrefetchProgress(done: 100, total: 100, failed: 0, bytes: 1);
      expect(p.isComplete, isTrue);
      expect(p.fraction, 1.0);
    });
  });

  group('Tile source coverage for prefetch', () {
    test('every style resolves to a prefetchable https template', () {
      for (final style in MapStyle.values) {
        final source = TileSource.forStyle(style);
        final url = source.urlFor(15, 100, 200);
        expect(url.startsWith('https://'), isTrue, reason: source.id);
        expect(url.contains('{'), isFalse, reason: source.id);
      }
    });
  });
}
