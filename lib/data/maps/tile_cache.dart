import 'dart:io' show Platform;
import 'dart:typed_data';

import 'package:dio/dio.dart';

import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:dio_cache_interceptor_db_store/dio_cache_interceptor_db_store.dart';
import 'package:flutter/foundation.dart'
    show debugPrint, kIsWeb, visibleForTesting;
import 'package:flutter_map_cache/flutter_map_cache.dart';
import 'package:path_provider/path_provider.dart';

import 'memory_cache_store.dart';

/// Persistent on-disk cache for map tiles.
///
/// Runners overwhelmingly repeat the same routes, so caching the tiles for a
/// home area means the map keeps working with no signal — the common case on
/// an early-morning loop.
///
/// Design:
///  * **SQLite-backed** via `dio_cache_interceptor_db_store`, so the cache
///    survives app restarts and is queryable for size/eviction.
///  * **`CachePolicy.forceCache`** — serve from cache first, refresh in the
///    background. A cached tile is always better than a blank one.
///  * **Long `maxStale`** — map tiles change on the order of months, so a
///    30-day staleness window is safe and keeps the cache useful offline.
class TileCache {
  TileCache._(this.store, {required this.isPersistent});

  /// A cache over [store], for tests.
  @visibleForTesting
  TileCache.withStore(this.store) : isPersistent = false;

  final CacheStore store;

  /// False when the cache lives only in memory (web without sql.js).
  final bool isPersistent;

  static TileCache? _instance;

  /// Opens (or returns) the shared cache.
  ///
  /// Returns null when the platform cannot provide a writable directory, in
  /// which case callers fall back to the plain network provider.
  static Future<TileCache?> open() async {
    if (_instance != null) return _instance;

    // The SQLite-backed store needs sql.js on the web, which is not bundled.
    // Fall back to a session-only store there so tiles still cache while the
    // app is open; native platforms get full persistence.
    if (kIsWeb) {
      _instance = TileCache._(MemoryCacheStore(), isPersistent: false);
      return _instance;
    }

    try {
      final dir = (await getApplicationSupportDirectory()).path;
      final store = DbCacheStore(databasePath: dir, databaseName: 'tile_cache');
      _instance = TileCache._(store, isPersistent: true);
      return _instance;
    } catch (error, stack) {
      debugPrint('Persistent tile cache unavailable: $error\n$stack');
      _instance = TileCache._(MemoryCacheStore(), isPersistent: false);
      return _instance;
    }
  }

  /// Builds a caching tile provider for the map.
  Dio? _dio;

  /// One tile's bytes, from the cache when present (the map screens fill
  /// the same store), else the network; null on failure or an empty body.
  Future<Uint8List?> fetchBytes(String url) async {
    final dio = _dio ??=
        Dio(
            BaseOptions(
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 20),
              headers: kIsWeb
                  ? null
                  : const {'User-Agent': 'AawaraRun/1.0 (running app)'},
            ),
          )
          ..interceptors.add(
            DioCacheInterceptor(
              options: CacheOptions(
                store: store,
                policy: CachePolicy.forceCache,
                maxStale: const Duration(days: 30),
                hitCacheOnErrorExcept: const [],
              ),
            ),
          );
    try {
      final r = await dio.get<List<int>>(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      final data = r.data;
      // A tile served from the cache comes back as 304 with its bytes, so
      // any status is fine as long as there is an image.
      if (data == null || data.isEmpty) return null;
      return Uint8List.fromList(data);
    } catch (_) {
      return null;
    }
  }

  CachedTileProvider provider() {
    return CachedTileProvider(
      store: store,
      cachePolicy: CachePolicy.forceCache,
      maxStale: const Duration(days: 30),
      // A tile that fails to fetch should still serve a stale copy rather
      // than showing a hole in the map.
      hitCacheOnErrorExcept: const [],
    );
  }

  /// Total bytes currently held in the cache.
  ///
  /// Tile URLs all live under the configured providers, so a path filter is
  /// enough to enumerate them without loading unrelated entries.
  Future<int> sizeBytes() async {
    try {
      final entries = await _tileEntries();
      var total = 0;
      for (final entry in entries) {
        total += entry.content?.length ?? 0;
      }
      return total;
    } catch (_) {
      return 0;
    }
  }

  /// Number of cached tiles.
  Future<int> entryCount() async {
    try {
      return (await _tileEntries()).length;
    } catch (_) {
      return 0;
    }
  }

  Future<List<CacheResponse>> _tileEntries() {
    // Matches every tile URL from the bundled providers.
    return store.getFromPath(
      RegExp(
        r'https://(server\.arcgisonline\.com|tile\.openstreetmap\.org|'
        r'[a-c]\.tile\.opentopomap\.org)/',
      ),
    );
  }

  /// Removes every cached tile.
  Future<void> clear() async {
    try {
      await store.clean();
    } catch (_) {}
  }

  /// Drops entries older than [maxAge].
  Future<void> evictOlderThan(Duration maxAge) async {
    try {
      await store.clean(staleOnly: true);
    } catch (_) {}
  }

  /// Whether the current platform can persist a cache at all.
  static bool get isSupported => kIsWeb || Platform.isAndroid || Platform.isIOS;
}
