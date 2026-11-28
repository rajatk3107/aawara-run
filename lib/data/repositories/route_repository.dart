import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/engines/route_geometry.dart';
import '../../domain/engines/route_privacy.dart';
import '../../domain/models/saved_route.dart';
import '../database/app_database.dart';

/// Saved routes: drawn on the map or taken from an activity.
class RouteRepository {
  RouteRepository(this._db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Saves a route, thinned to a point about every 10 m. [elevations], if
  /// given, has one height per point in [points].
  Future<SavedRoute> create(
    String name,
    List<RoutePoint> points, {
    double? gain,
    List<double>? elevations,
    String? sourceActivityId,
  }) async {
    if (points.length < 2) throw ArgumentError('A route needs two points');
    if (elevations != null && elevations.length != points.length) {
      throw ArgumentError('One height per point');
    }
    final keep = RouteGeometry.thinIndices(points);
    final kept = [for (final i in keep) points[i]];
    final route = SavedRoute(
      id: const Uuid().v4(),
      name: name,
      meters: RouteGeometry.length(kept),
      gain: gain,
      points: kept,
      elevations: elevations == null
          ? null
          : [for (final i in keep) elevations[i]],
      sourceActivityId: sourceActivityId,
      createdAt: _now(),
    );
    await _db
        .into(_db.routes)
        .insert(
          RoutesCompanion.insert(
            id: route.id,
            name: route.name,
            distanceMeters: route.meters,
            elevationGain: Value(route.gain),
            pointsJson: jsonEncode([
              for (final (lat, lon) in route.points) [lat, lon],
            ]),
            elevationsJson: Value(
              route.elevations == null ? null : jsonEncode(route.elevations),
            ),
            sourceActivityId: Value(route.sourceActivityId),
            createdAt: route.createdAt,
          ),
        );
    return route;
  }

  /// A route along an activity's track, with its heights and climb.
  Future<SavedRoute> fromActivity(String activityId, String name) async {
    final activity = await (_db.select(
      _db.activities,
    )..where((a) => a.id.equals(activityId))).getSingleOrNull();
    final rows =
        await (_db.select(_db.gpsPoints)
              ..where((p) => p.activityId.equals(activityId))
              ..orderBy([(p) => OrderingTerm.asc(p.sequence)]))
            .get();
    if (activity == null || rows.length < 2) {
      throw StateError('This activity has no GPS track');
    }
    final hasHeights = rows.every((r) => r.altitude != null);
    return create(
      name,
      [for (final r in rows) (r.lat, r.lon)],
      gain: activity.elevationGain,
      elevations: hasHeights ? [for (final r in rows) r.altitude!] : null,
      sourceActivityId: activityId,
    );
  }

  /// Newest first.
  Future<List<SavedRoute>> all() async {
    final rows = await (_db.select(
      _db.routes,
    )..orderBy([(r) => OrderingTerm.desc(r.createdAt)])).get();
    return rows.map(_fromRow).toList();
  }

  Future<SavedRoute?> byId(String id) async {
    final row = await (_db.select(
      _db.routes,
    )..where((r) => r.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  Future<void> rename(String id, String name) => (_db.update(
    _db.routes,
  )..where((r) => r.id.equals(id))).write(RoutesCompanion(name: Value(name)));

  Future<void> delete(String id) =>
      (_db.delete(_db.routes)..where((r) => r.id.equals(id))).go();

  static SavedRoute _fromRow(RouteRow r) {
    final pts = (jsonDecode(r.pointsJson) as List)
        .map<RoutePoint>(
          (p) => ((p[0] as num).toDouble(), (p[1] as num).toDouble()),
        )
        .toList();
    final ele = r.elevationsJson == null
        ? null
        : (jsonDecode(r.elevationsJson!) as List)
              .map((e) => (e as num).toDouble())
              .toList();
    return SavedRoute(
      id: r.id,
      name: r.name,
      meters: r.distanceMeters,
      gain: r.elevationGain,
      points: pts,
      elevations: ele,
      sourceActivityId: r.sourceActivityId,
      createdAt: r.createdAt,
    );
  }
}
