import 'dart:typed_data';

import 'package:aawara_run/data/maps/tile_prefetcher.dart';
import 'package:aawara_run/data/maps/tile_sources.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/memory_cache_store.dart';

/// Fails the first N requests per URL, then succeeds.
class _FlakyAdapter implements HttpClientAdapter {
  _FlakyAdapter({this.failuresPerUrl = 1});

  final int failuresPerUrl;
  final Map<String, int> _attempts = {};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final url = options.uri.toString();
    final n = (_attempts[url] ?? 0) + 1;
    _attempts[url] = n;

    if (n <= failuresPerUrl) {
      throw DioException(requestOptions: options, message: 'throttled');
    }
    return ResponseBody.fromBytes(
      Uint8List.fromList(List.filled(256, 1)),
      200,
      headers: {
        'content-type': ['image/png'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

/// Always returns an empty body, like a throttled tile server.
class _EmptyAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return ResponseBody.fromBytes(
      Uint8List(0),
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
  final tiles = TilePrefetcher.tilesForAreaStatic(
    lat: 12.9716,
    lon: 77.5946,
    radiusMeters: 150,
    minZoom: 16,
    maxZoom: 16,
  );

  group('Prefetch retries', () {
    test('recovers from transient failures', () async {
      final store = MemoryCacheStore();
      final dio = Dio()..httpClientAdapter = _FlakyAdapter(failuresPerUrl: 1);

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      expect(events.last.failed, 0, reason: 'retries should recover');
      expect(store.entries.length, tiles.length);
    });

    test('gives up after maxRetries and counts the failure', () async {
      final store = MemoryCacheStore();
      final dio = Dio()
        ..httpClientAdapter = _FlakyAdapter(failuresPerUrl: 99);

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      expect(events.last.failed, tiles.length);
      expect(store.entries, isEmpty);
    });

    test('treats an empty 200 body as a failure', () async {
      final store = MemoryCacheStore();
      final dio = Dio()..httpClientAdapter = _EmptyAdapter();

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      expect(events.last.failed, tiles.length);
      expect(store.entries, isEmpty);
    });

    test('progress still reaches completion when everything fails', () async {
      final store = MemoryCacheStore();
      final dio = Dio()..httpClientAdapter = _EmptyAdapter();

      final prefetcher = TilePrefetcher(store: store, dio: dio);
      final events = await prefetcher
          .download(tiles: tiles, source: TileSource.esriDark)
          .toList();

      expect(events.last.done, tiles.length);
      expect(events.last.isComplete, isTrue);
    });
  });
}
