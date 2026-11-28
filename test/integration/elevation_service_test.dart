import 'dart:convert';

import 'package:aawara_run/data/routing/elevation_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final points = [for (var i = 0; i < 150; i++) (12.0 + i / 1000, 77.0)];

  test('asks in batches of 100 and keeps the order', () async {
    final urls = <Uri>[];
    final service = OpenMeteoElevation(
      MockClient((r) async {
        urls.add(r.url);
        final lats = r.url.queryParameters['latitude']!.split(',');
        return http.Response(
          jsonEncode({
            'elevation': [for (final l in lats) (double.parse(l) - 12) * 1000],
          }),
          200,
        );
      }),
    );
    final e = await service.elevations(points);
    expect(urls, hasLength(2));
    expect(urls.first.host, 'api.open-meteo.com');
    expect(urls.first.path, '/v1/elevation');
    expect(urls.first.queryParameters['longitude']!.split(','), hasLength(100));
    expect(e, hasLength(150));
    expect(e!.first, closeTo(0, 1e-6));
    expect(e.last, closeTo(149, 1e-6));
  });

  test('any failure gives null', () async {
    expect(
      await OpenMeteoElevation(
        MockClient((_) async => http.Response('', 500)),
      ).elevations(points),
      isNull,
    );
    expect(
      await OpenMeteoElevation(
        MockClient(
          (_) async => http.Response(
            jsonEncode({
              'elevation': [1],
            }),
            200,
          ),
        ),
      ).elevations(points),
      isNull,
      reason: 'wrong count',
    );
    expect(
      await OpenMeteoElevation(
        MockClient((_) async => throw http.ClientException('offline')),
      ).elevations(points),
      isNull,
    );
    expect(
      await OpenMeteoElevation(
        MockClient((_) async => http.Response('', 200)),
      ).elevations(const []),
      isEmpty,
    );
  });
}
