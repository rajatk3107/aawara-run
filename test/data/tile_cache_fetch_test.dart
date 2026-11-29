import 'dart:io';

import 'package:aawara_run/data/maps/memory_cache_store.dart';
import 'package:aawara_run/data/maps/tile_cache.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late HttpServer server;
  var hits = 0;
  final tile = List<int>.generate(64, (i) => i);

  setUp(() async {
    hits = 0;
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((req) {
      hits++;
      req.response
        ..headers.contentType = ContentType('image', 'png')
        ..add(req.uri.path.contains('missing') ? const [] : tile)
        ..close();
    });
  });
  tearDown(() => server.close(force: true));

  String url(String name) => 'http://127.0.0.1:${server.port}/$name.png';

  test('a tile served from the cache still comes back', () async {
    final cache = TileCache.withStore(MemoryCacheStore());
    expect(await cache.fetchBytes(url('1/0/0')), tile);
    // The second fetch is answered by the cache (status 304).
    expect(await cache.fetchBytes(url('1/0/0')), tile);
    expect(hits, 1);
  });

  test('an empty tile is a miss', () async {
    final cache = TileCache.withStore(MemoryCacheStore());
    expect(await cache.fetchBytes(url('missing')), isNull);
  });
}
