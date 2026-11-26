import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// Volatile [CacheStore] used where a persistent backend is unavailable.
///
/// On the web the SQLite-backed store needs `sql.js` to be wired into
/// `index.html`. Rather than fail every tile write, we fall back to this
/// in-memory store: tiles are still cached for the session, so the map and
/// prefetch flow work, they just do not survive a reload.
class MemoryCacheStore extends CacheStore {
  final Map<String, CacheResponse> _entries = {};

  int get length => _entries.length;

  @override
  Future<bool> exists(String key) async => _entries.containsKey(key);

  @override
  Future<CacheResponse?> get(String key) async => _entries[key];

  @override
  Future<List<CacheResponse>> getFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) async {
    return _entries.values
        .where((e) => pathPattern.hasMatch(e.url))
        .toList();
  }

  @override
  Future<void> set(CacheResponse response) async {
    _entries[response.key] = response;
  }

  @override
  Future<void> delete(String key, {bool staleOnly = false}) async {
    _entries.remove(key);
  }

  @override
  Future<void> deleteFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) async {
    _entries.removeWhere((_, e) => pathPattern.hasMatch(e.url));
  }

  @override
  Future<void> clean({
    CachePriority priorityOrBelow = CachePriority.high,
    bool staleOnly = false,
  }) async {
    _entries.clear();
  }

  @override
  Future<void> close() async {}
}
