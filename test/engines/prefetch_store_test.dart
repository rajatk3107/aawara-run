import 'dart:typed_data';

import 'package:aawara_run/data/maps/tile_prefetcher.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_cache_store.dart';

class _PngAdapter implements HttpClientAdapter {
  _PngAdapter({this.failOn = const {}});
  final Set<String> failOn;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (failOn.any((f) => options.uri.toString().contains(f))) {
      throw DioException(requestOptions: options, message: 'fail');
    }
    return ResponseBody.fromBytes(
      Uint8List.fromList(List.filled(1024, 3)),
      200,
      headers: {
        'content-type': ['image/png'],
        'cache-control': ['max-age=2592000'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('Prefetch writes into the cache store', () {
    test('every downloaded tile is persisted', () async {
      final store = MemoryCacheStore();
      final dio = Dio()..httpClientAdapter = _PngAdapter();

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 200,
        minZoom: 15,
        maxZoom: 15,
      );

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      expect(store.entries.length, tiles.length);
      // Every stored entry points at a real tile URL.
      for (final entry in store.entries.values) {
        expect(entry.url, contains('arcgisonline.com'));
        expect(entry.content, isNotNull);
        expect(entry.content!.length, 1024);
      }
    });

    test('a second download of the same area is served from cache', () async {
      final store = MemoryCacheStore();
      final adapter = _PngAdapter();
      final dio = Dio()..httpClientAdapter = adapter;

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 150,
        minZoom: 16,
        maxZoom: 16,
      );

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();
      final afterFirst = store.entries.length;

      await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      // No new entries: the cache satisfied the second pass.
      expect(store.entries.length, afterFirst);
    });

    test('failed tiles are not persisted', () async {
      final store = MemoryCacheStore();
      final dio = Dio()..httpClientAdapter = _PngAdapter(failOn: {'/15/'});

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 300,
        minZoom: 15,
        maxZoom: 16,
      );

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      final z15Count = tiles.where((t) => t.z == 15).length;
      expect(events.last.failed, z15Count);
      expect(store.entries.length, tiles.length - z15Count);
    });

    test('stored entries are queryable by provider path', () async {
      final store = MemoryCacheStore();
      final dio = Dio()..httpClientAdapter = _PngAdapter();

      final tiles = TilePrefetcher.tilesForAreaStatic(
        lat: 12.9716,
        lon: 77.5946,
        radiusMeters: 150,
        minZoom: 16,
        maxZoom: 16,
      );

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      await prefetcher
          .download(tiles: tiles, source: TileSource.osm)
          .toList();

      final found = await store.getFromPath(
        RegExp(r'https://tile\.openstreetmap\.org/'),
      );
      expect(found.length, tiles.length);
    });
  });
}
