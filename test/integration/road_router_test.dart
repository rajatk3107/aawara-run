import 'dart:convert';

import 'package:aawara_run/data/routing/road_router.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  const from = (12.9716, 77.5946), to = (12.9800, 77.6000);

  test('asks the foot router in lon,lat order and reads the geometry', () async {
    late http.Request seen;
    final router = OsrmRouter(
      MockClient((r) async {
        seen = r;
        return http.Response(
          jsonEncode({
            'code': 'Ok',
            'routes': [
              {
                'distance': 1200.5,
                'geometry': {
                  'type': 'LineString',
                  'coordinates': [
                    [77.5946, 12.9716],
                    [77.5970, 12.9750],
                    [77.6000, 12.9800],
                  ],
                },
              },
            ],
          }),
          200,
        );
      }),
    );
    final pts = await router.route(from, to);
    expect(
      seen.url.toString(),
      'https://routing.openstreetmap.de/routed-foot/route/v1/foot/77.5946,12.9716;77.6,12.98?overview=full&geometries=geojson',
    );
    expect(seen.headers['User-Agent'], 'AawaraRun/1.0 (com.aawara.aawara_run)');
    expect(pts, [(12.9716, 77.5946), (12.9750, 77.5970), (12.9800, 77.6000)]);
  });

  test('no route, server errors, bad JSON and no network give null', () async {
    Future<List<(double, double)>?> with_(MockClientHandler h) =>
        OsrmRouter(MockClient(h)).route(from, to);
    expect(
      await with_(
        (_) async =>
            http.Response(jsonEncode({'code': 'NoRoute', 'routes': []}), 200),
      ),
      isNull,
    );
    expect(await with_((_) async => http.Response('oops', 500)), isNull);
    expect(await with_((_) async => http.Response('{not json', 200)), isNull);
    expect(
      await with_((_) async => throw http.ClientException('offline')),
      isNull,
    );
    expect(
      await with_(
        (_) async => http.Response(
          jsonEncode({
            'code': 'Ok',
            'routes': [
              {
                'geometry': {'coordinates': []},
              },
            ],
          }),
          200,
        ),
      ),
      isNull,
    );
  });
}
