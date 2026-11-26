import 'dart:math' as math;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import 'tile_sources.dart';

/// Progress of an offline-area download.
class PrefetchProgress {
  const PrefetchProgress({
    required this.done,
    required this.total,
    required this.failed,
    required this.bytes,
  });

  final int done;
  final int total;
  final int failed;
  final int bytes;

  double get fraction => total == 0 ? 0 : done / total;
  bool get isComplete => done >= total;
}

/// Downloads every tile covering a geographic area so it is available offline.
///
/// This is the feature that makes the cache genuinely useful: a runner who
/// does the same park loop every morning can pre-download that area once and
/// then record with no signal at all.
///
/// Tiles are fetched through the same [TileCache] store the map reads from, so
/// a prefetched area is served from cache instantly on the next run.
class TilePrefetcher {
  TilePrefetcher({required this.store, Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 20),
                // Tile providers require an identifying User-Agent and will
                // throttle or block generic clients. Browsers refuse to set
                // this header, so it is only applied on native platforms.
                headers: kIsWeb
                    ? null
                    : const {'User-Agent': 'AawaraRun/1.0 (running app)'},
              ),
            ) {
    // The interceptor is what actually writes responses into the store.
    // Without it the per-request CacheOptions are inert and nothing is cached.
    _dio.interceptors.add(
      DioCacheInterceptor(
        options: CacheOptions(
          store: store,
          policy: CachePolicy.forceCache,
          maxStale: const Duration(days: 30),
          hitCacheOnErrorExcept: const [],
        ),
      ),
    );
  }

  /// The same store the map's tile provider reads from, so prefetched tiles
  /// are served from cache on the next run.
  final CacheStore store;
  final Dio _dio;

  /// Hard cap so a mis-set radius cannot download the planet.
  static const int maxTiles = 1200;

  /// Attempts per tile before it is counted as failed.
  static const int maxRetries = 3;

  /// Enumerates the tiles covering a square area around a centre point.
  ///
  /// [radiusMeters] is the half-width of the square. Zoom levels from
  /// [minZoom] to [maxZoom] are included, which is what makes the area usable
  /// at every scale the user might zoom to.
  List<TileCoordinate> tilesForArea({
    required double lat,
    required double lon,
    required double radiusMeters,
    int minZoom = 13,
    int maxZoom = 16,
  }) =>
      tilesForAreaStatic(
        lat: lat,
        lon: lon,
        radiusMeters: radiusMeters,
        minZoom: minZoom,
        maxZoom: maxZoom,
      );

  /// Pure tile enumeration — no cache or network involved, so it is directly
  /// unit-testable.
  static List<TileCoordinate> tilesForAreaStatic({
    required double lat,
    required double lon,
    required double radiusMeters,
    int minZoom = 13,
    int maxZoom = 16,
  }) {
    final out = <TileCoordinate>[];

    // Convert the radius to a lat/lon delta.
    const metersPerDegreeLat = 111320.0;
    final dLat = radiusMeters / metersPerDegreeLat;
    final cosLat = math.cos(lat * math.pi / 180).clamp(0.01, 1.0);
    final dLon = radiusMeters / (metersPerDegreeLat * cosLat);

    for (var z = minZoom; z <= maxZoom; z++) {
      final n = 1 << z;
      final x1 = _lonToTileX(lon - dLon, n);
      final x2 = _lonToTileX(lon + dLon, n);
      final y1 = _latToTileY(lat + dLat, n);
      final y2 = _latToTileY(lat - dLat, n);

      for (var x = x1; x <= x2; x++) {
        for (var y = y1; y <= y2; y++) {
          out.add(TileCoordinate(z: z, x: x, y: y));
          if (out.length >= maxTiles) return out;
        }
      }
    }
    return out;
  }

  static int _lonToTileX(double lon, int n) =>
      (((lon + 180.0) / 360.0) * n).floor().clamp(0, n - 1);

  static int _latToTileY(double lat, int n) {
    final rad = lat * math.pi / 180.0;
    final y = ((1.0 -
                math.log(math.tan(rad) + 1.0 / math.cos(rad)) / math.pi) /
            2.0) *
        n;
    return y.floor().clamp(0, n - 1);
  }

  /// Downloads [tiles] for [source], reporting progress as it goes.
  ///
  /// Already-cached tiles are skipped, so re-running a download is cheap.
  Stream<PrefetchProgress> download({
    required List<TileCoordinate> tiles,
    required TileSource source,
    int concurrency = 4,
  }) async* {
    var done = 0;
    var failed = 0;
    var bytes = 0;

    final queue = [...tiles];
    final workers = <Future<void>>[];

    Future<void> worker() async {
      while (queue.isNotEmpty) {
        final tile = queue.removeLast();
        final url = source.urlFor(tile.z, tile.x, tile.y);

        // Retry transient failures. Tile servers routinely return 429/503
        // under burst load, and a single attempt makes the download look
        // broken when it is merely throttled.
        var attempt = 0;
        var ok = false;
        while (attempt < maxRetries && !ok) {
          try {
            final response = await _dio.get<List<int>>(
              url,
              options: Options(
                responseType: ResponseType.bytes,
                // Cache-first: a tile already on disk is not re-fetched.
                extra: CacheOptions(
                  store: store,
                  policy: CachePolicy.forceCache,
                  maxStale: const Duration(days: 30),
                  hitCacheOnErrorExcept: const [],
                ).toExtra(),
              ),
            );
            final data = response.data;
            // A tile server can return 200 with an empty body when throttled.
            if (data != null && data.isNotEmpty) {
              bytes += data.length;
              ok = true;
            } else {
              // The cache interceptor already stored this empty response.
              // Evict it, or the map would render a permanent blank tile
              // even after the network recovers.
              try {
                await store.delete(
                  CacheOptions.defaultCacheKeyBuilder(
                    RequestOptions(path: url),
                  ),
                );
              } catch (_) {}
            }
          } catch (_) {
            // Fall through to the backoff below.
          }

          if (!ok) {
            attempt++;
            if (attempt < maxRetries) {
              // Exponential backoff with jitter so parallel workers do not
              // retry in lockstep and re-trigger the throttle.
              final backoff = 250 * (1 << (attempt - 1));
              final jitter = math.Random().nextInt(150);
              await Future<void>.delayed(
                Duration(milliseconds: backoff + jitter),
              );
            }
          }
        }

        if (!ok) failed++;
        done++;
      }
    }

    for (var i = 0; i < concurrency; i++) {
      workers.add(worker());
    }

    // Emit progress while the workers drain the queue.
    while (done < tiles.length) {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      yield PrefetchProgress(
        done: done,
        total: tiles.length,
        failed: failed,
        bytes: bytes,
      );
    }

    await Future.wait(workers);
    yield PrefetchProgress(
      done: tiles.length,
      total: tiles.length,
      failed: failed,
      bytes: bytes,
    );
  }
}

class TileCoordinate {
  const TileCoordinate({required this.z, required this.x, required this.y});
  final int z;
  final int x;
  final int y;

  @override
  String toString() => '$z/$x/$y';
}
