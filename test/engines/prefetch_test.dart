import 'dart:typed_data';

import 'package:aawara_run/data/maps/tile_prefetcher.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_cache_store.dart';

/// Records every URL requested and returns a fake PNG payload.
class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter({this.failOn = const {}});

  final List<String> requested = [];
  final Set<String> failOn;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requested.add(options.uri.toString());
    if (failOn.any((f) => options.uri.toString().contains(f))) {
      throw DioException(
        requestOptions: options,
        message: 'simulated failure',
      );
    }
    return ResponseBody.fromBytes(
      Uint8List.fromList(List.filled(512, 7)),
      200,
      headers: {
        'content-type': ['image/png'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('TilePrefetcher download', () {
    test('requests every tile in the set', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 200,
        minZoom: 15,
        maxZoom: 15,
      );

      final prefetcher = TilePrefetcher(store: MemoryCacheStore(), dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      expect(adapter.requested.length, tiles.length);
      expect(events.last.done, tiles.length);
      expect(events.last.isComplete, isTrue);
      expect(events.last.failed, 0);
      expect(events.last.bytes, tiles.length * 512);
    });

    test('reports progress monotonically', () async {
      final dio = Dio()..httpClientAdapter = _RecordingAdapter();
      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 400,
        minZoom: 15,
        maxZoom: 16,
      );

      final prefetcher = TilePrefetcher(store: MemoryCacheStore(), dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      var previous = -1;
      for (final e in events) {
        expect(e.done, greaterThanOrEqualTo(previous));
        previous = e.done;
      }
      expect(events.last.fraction, 1.0);
    });

    test('counts failures without aborting the whole download', () async {
      final adapter = _RecordingAdapter(failOn: {'/15/'});
      final dio = Dio()..httpClientAdapter = adapter;

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 300,
        minZoom: 15,
        maxZoom: 16,
      );

      final prefetcher = TilePrefetcher(store: MemoryCacheStore(), dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      final last = events.last;
      expect(last.done, tiles.length);
      expect(last.failed, greaterThan(0));
      // z16 tiles still succeeded.
      expect(last.failed, lessThan(tiles.length));
    });

    test('uses the requested tile source template', () async {
      final adapter = _RecordingAdapter();
      final dio = Dio()..httpClientAdapter = adapter;

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 150,
        minZoom: 16,
        maxZoom: 16,
      );

      final prefetcher = TilePrefetcher(store: MemoryCacheStore(), dio: dio);
      await prefetcher
          .download(tiles: tiles, source: TileSource.osm)
          .toList();

      expect(
        adapter.requested.every((u) => u.contains('tile.openstreetmap.org')),
        isTrue,
      );
    });

    test('an empty tile set completes immediately', () async {
      final dio = Dio()..httpClientAdapter = _RecordingAdapter();
      final prefetcher = TilePrefetcher(store: MemoryCacheStore(), dio: dio);

      final events = await prefetcher
          .download(tiles: const [], source: TileSource.esriDark)
          .toList();

      // An empty set still emits one terminal progress event so callers can
      // render a completed state without special-casing.
      expect(events.length, 1);
      expect(events.single.isComplete, isTrue);
      expect(events.single.total, 0);
    });
  });
}

