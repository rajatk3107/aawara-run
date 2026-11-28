import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../domain/engines/route_privacy.dart';

/// Finds a path along footpaths and roads between two points.
abstract class RoadRouter {
  /// The path as (lat, lon) points, or null when it can't be found (no
  /// connection, no route, server trouble).
  Future<List<RoutePoint>?> route(RoutePoint from, RoutePoint to);
}

/// The public OpenStreetMap foot router (FOSSGIS). No key; fair use.
class OsrmRouter implements RoadRouter {
  OsrmRouter(
    this._client, {
    this.base = 'https://routing.openstreetmap.de/routed-foot',
  });

  final http.Client _client;
  final String base;

  static const userAgent = 'AawaraRun/1.0 (com.aawara.aawara_run)';
  static const timeout = Duration(seconds: 10);

  @override
  Future<List<RoutePoint>?> route(RoutePoint from, RoutePoint to) async {
    final url = Uri.parse(
      '$base/route/v1/foot/${from.$2},${from.$1};${to.$2},${to.$1}'
      '?overview=full&geometries=geojson',
    );
    try {
      final r = await _client
          .get(url, headers: const {'User-Agent': userAgent})
          .timeout(timeout);
      if (r.statusCode != 200) return null;
      final body = jsonDecode(r.body);
      if (body is! Map || body['code'] != 'Ok') return null;
      final routes = body['routes'];
      if (routes is! List || routes.isEmpty) return null;
      final coords = routes.first['geometry']?['coordinates'];
      if (coords is! List || coords.length < 2) return null;
      return [
        for (final c in coords)
          ((c[1] as num).toDouble(), (c[0] as num).toDouble()),
      ];
    } catch (_) {
      return null;
    }
  }
}
