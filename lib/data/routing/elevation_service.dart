import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/engines/route_privacy.dart';

/// Ground height for points on a route.
abstract class ElevationService {
  /// Metres above sea level for each point, in order, or null on any
  /// failure.
  Future<List<double>?> elevations(List<RoutePoint> points);
}

/// Open-Meteo's elevation API (no key), 100 points per request.
class OpenMeteoElevation implements ElevationService {
  OpenMeteoElevation(this._client);

  final http.Client _client;

  static const batch = 100;
  static const timeout = Duration(seconds: 10);

  @override
  Future<List<double>?> elevations(List<RoutePoint> points) async {
    final out = <double>[];
    try {
      for (var i = 0; i < points.length; i += batch) {
        final chunk = points.sublist(
          i,
          i + batch > points.length ? points.length : i + batch,
        );
        final url = Uri.https('api.open-meteo.com', '/v1/elevation', {
          'latitude': chunk.map((p) => p.$1.toStringAsFixed(5)).join(','),
          'longitude': chunk.map((p) => p.$2.toStringAsFixed(5)).join(','),
        });
        final r = await _client.get(url).timeout(timeout);
        if (r.statusCode != 200) return null;
        final body = jsonDecode(r.body);
        final list = body is Map ? body['elevation'] : null;
        if (list is! List || list.length != chunk.length) return null;
        out.addAll(list.map((e) => (e as num).toDouble()));
      }
    } catch (_) {
      return null;
    }
    return out;
  }
}
