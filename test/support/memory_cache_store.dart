import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

/// In-memory [CacheStore] for tests.
///
/// Implements the real contract (including [pathExists]) so the cache
/// interceptor behaves exactly as it does against SQLite.
class MemoryCacheStore extends CacheStore {
  final Map<String, CacheResponse> entries = {};

  @override
  Future<bool> exists(String key) async => entries.containsKey(key);

  @override
  Future<CacheResponse?> get(String key) async => entries[key];

  @override
  Future<List<CacheResponse>> getFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) async {
    return entries.values
        .where((e) => pathPattern.hasMatch(e.url))
        .toList();
  }

  @override
  Future<void> set(CacheResponse response) async {
    entries[response.key] = response;
  }

  @override
  Future<void> delete(String key, {bool staleOnly = false}) async {
    entries.remove(key);
  }

  @override
  Future<void> deleteFromPath(
    RegExp pathPattern, {
    Map<String, String?>? queryParams,
  }) async {
    entries.removeWhere((_, e) => pathPattern.hasMatch(e.url));
  }

  @override
  Future<void> clean({
    CachePriority priorityOrBelow = CachePriority.high,
    bool staleOnly = false,
  }) async {
    entries.clear();
  }

  @override
  Future<void> close() async {}
}
