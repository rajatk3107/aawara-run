import 'package:aawara_run/application/route_draft.dart';
import 'package:aawara_run/core/utils/geo.dart';
import 'package:aawara_run/data/routing/elevation_service.dart';
import 'package:aawara_run/data/routing/road_router.dart';
import 'package:aawara_run/domain/engines/route_privacy.dart';
import 'package:flutter_test/flutter_test.dart';

/// Routes via a point 100 m east of the straight line's middle.
class _Router implements RoadRouter {
  bool fail = false;
  int calls = 0;
  @override
  Future<List<RoutePoint>?> route(RoutePoint a, RoutePoint b) async {
    calls++;
    if (fail) return null;
    final mid = ((a.$1 + b.$1) / 2, (a.$2 + b.$2) / 2);
    return [a, Geo.offset(mid.$1, mid.$2, 0, 100), b];
  }
}

class _Heights implements ElevationService {
  bool fail = false;
  int calls = 0;
  @override
  Future<List<double>?> elevations(List<RoutePoint> pts) async {
    calls++;
    if (fail) return null;
    // Climbs 1 m per sample.
    return [for (var i = 0; i < pts.length; i++) 900.0 + i];
  }
}

void main() {
  const lat0 = 12.9716, lon0 = 77.5946;
  RoutePoint north(double m) => Geo.offset(lat0, lon0, m, 0);
  late _Router router;
  late _Heights heights;
  late RouteDraft draft;

  setUp(() {
    router = _Router();
    heights = _Heights();
    draft = RouteDraft(router, heights);
  });

  test('taps make snapped legs between them', () async {
    await draft.add(north(0));
    await draft.add(north(400));
    await draft.add(north(800));
    expect(draft.waypoints, hasLength(3));
    expect(router.calls, 2);
    // Each 400 m leg detours 100 m east: 2 × √(200² + 100²) ≈ 447 m.
    expect(draft.meters, closeTo(894, 3));
    expect(draft.points.first, north(0));
    expect(draft.points.last, north(800));
    expect(draft.points, hasLength(5)); // joints aren't doubled
    expect(draft.fellBack, isFalse);
  });

  test('without a connection legs are straight and it says so', () async {
    router.fail = true;
    await draft.add(north(0));
    await draft.add(north(400));
    expect(draft.meters, closeTo(400, 1));
    expect(draft.fellBack, isTrue);
  });

  test('with snapping off legs are straight', () async {
    draft.snap = false;
    await draft.add(north(0));
    await draft.add(north(400));
    expect(router.calls, 0);
    expect(draft.meters, closeTo(400, 1));
    expect(draft.fellBack, isFalse);
  });

  test('undo takes back the last tap and its leg', () async {
    await draft.add(north(0));
    await draft.add(north(400));
    await draft.add(north(800));
    await draft.undo();
    expect(draft.waypoints, hasLength(2));
    expect(draft.meters, closeTo(447, 2));
    await draft.undo();
    await draft.undo();
    expect(draft.waypoints, isEmpty);
    expect(draft.points, isEmpty);
    await draft.undo(); // nothing left: no error
  });

  test('the climb comes from the height service, or stays unknown', () async {
    await draft.add(north(0));
    expect(draft.gain, isNull);
    await draft.add(north(1000));
    expect(heights.calls, 1);
    expect(draft.gain, greaterThan(0));
    heights.fail = true;
    await draft.add(north(2000));
    expect(draft.gain, isNull);
  });

  test('quick taps are handled in order', () async {
    final a = draft.add(north(0));
    final b = draft.add(north(400));
    final c = draft.add(north(800));
    await Future.wait([a, b, c]);
    expect(draft.points.first, north(0));
    expect(draft.points.last, north(800));
    expect(draft.waypoints, [north(0), north(400), north(800)]);
  });

  test('clear empties it', () async {
    await draft.add(north(0));
    await draft.add(north(400));
    draft.clear();
    expect(draft.points, isEmpty);
    expect(draft.gain, isNull);
    expect(draft.canSave, isFalse);
  });

  test('a leg finishing after the builder closed is harmless', () async {
    await draft.add(north(0));
    final pending = draft.add(north(400));
    draft.dispose();
    await pending;
  });
}
