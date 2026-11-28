import 'package:health/health.dart';

import '../../domain/models/sport.dart';
import '../repositories/activity_repository.dart';

/// An activity as Health Connect sees it.
class HealthActivity {
  const HealthActivity({
    required this.id,
    required this.name,
    required this.sport,
    required this.start,
    required this.end,
    required this.meters,
    required this.calories,
  });

  final String id;
  final String name;
  final SportType sport;
  final DateTime start;
  final DateTime end;
  final double meters;
  final int calories;
}

/// Android Health Connect: send runs there, and read heart rate recorded
/// by a watch or band (e.g. through Samsung Health).
abstract class HealthSync {
  /// Asks for access to workouts and heart rate; false when refused or
  /// when Health Connect isn't available.
  Future<bool> requestAccess();
  Future<bool> writeActivity(HealthActivity a);

  /// Heart-rate samples between [from] and [to], oldest first.
  Future<List<(DateTime, int)>> heartRate(DateTime from, DateTime to);
}

/// How far back Health Connect lets an app read without the extra
/// history permission.
const healthHistoryWindow = Duration(days: 30);

/// Sends a saved activity to Health Connect. Never throws: a failure just
/// returns false, so saving is never held up.
Future<bool> sendActivityToHealth(
  HealthSync health,
  ActivityRepository activities,
  String activityId,
) async {
  try {
    final row = await activities.activityById(activityId);
    if (row == null) return false;
    return await health.writeActivity(
      HealthActivity(
        id: row.id,
        name: row.name,
        sport: SportType.fromId(row.sportType),
        start: row.startedAt,
        end:
            row.endedAt ??
            row.startedAt.add(Duration(milliseconds: row.elapsedMs)),
        meters: row.distanceMeters,
        calories: row.calories,
      ),
    );
  } catch (_) {
    return false;
  }
}

/// Fills an activity's heart rate from Health Connect samples recorded
/// during it. Returns the message to show.
Future<String> fillHeartRateFromHealth(
  HealthSync health,
  ActivityRepository activities,
  String activityId,
) async {
  if (!await health.requestAccess()) {
    return "Health Connect access wasn't given";
  }
  final points = await activities.pointsFor(activityId);
  if (points.isEmpty) return 'This activity has no GPS track';
  final times = [for (final p in points) p.timestamp];
  final samples = await health.heartRate(times.first, times.last);
  final hr = alignHeartRate(times, samples);
  if (hr.every((b) => b == null)) {
    return 'No heart rate in Health Connect for this activity';
  }
  await activities.setHeartRates(activityId, hr);
  return 'Heart rate added from Health Connect';
}

/// For each point time, the bpm of the nearest sample within [within]
/// (ties go to the later sample), or null.
List<int?> alignHeartRate(
  List<DateTime> points,
  List<(DateTime, int)> samples, {
  Duration within = const Duration(seconds: 10),
}) {
  if (samples.isEmpty) return List.filled(points.length, null);
  final sorted = [...samples]..sort((a, b) => a.$1.compareTo(b.$1));
  final out = <int?>[];
  var j = 0;
  for (final t in points) {
    while (j + 1 < sorted.length && !sorted[j + 1].$1.isAfter(t)) {
      j++;
    }
    (DateTime, int)? best;
    var bestGap = within + const Duration(microseconds: 1);
    for (final k in [j, j + 1]) {
      if (k < 0 || k >= sorted.length) continue;
      final gap = sorted[k].$1.difference(t).abs();
      if (gap <= within && gap <= bestGap) {
        best = sorted[k];
        bestGap = gap;
      }
    }
    out.add(best?.$2);
  }
  return out;
}

/// The `health` package's Health Connect implementation.
class HealthConnectSync implements HealthSync {
  final _health = Health();
  bool _configured = false;

  static const _types = [
    HealthDataType.WORKOUT,
    HealthDataType.DISTANCE_DELTA,
    HealthDataType.TOTAL_CALORIES_BURNED,
    HealthDataType.HEART_RATE,
  ];

  Future<void> _ready() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  @override
  Future<bool> requestAccess() async {
    try {
      await _ready();
      if (!await _health.isHealthConnectAvailable()) return false;
      // Write runs (with their distance and calories); read heart rate.
      return await _health.requestAuthorization(
        _types,
        permissions: const [
          HealthDataAccess.WRITE,
          HealthDataAccess.WRITE,
          HealthDataAccess.WRITE,
          HealthDataAccess.READ,
        ],
      );
    } catch (_) {
      return false;
    }
  }

  static HealthWorkoutActivityType _type(SportType s) => switch (s) {
    SportType.run || SportType.trailRun => HealthWorkoutActivityType.RUNNING,
    SportType.walk => HealthWorkoutActivityType.WALKING,
    SportType.hike => HealthWorkoutActivityType.HIKING,
    SportType.ride ||
    SportType.mountainBikeRide ||
    SportType.gravelRide ||
    SportType.eBikeRide => HealthWorkoutActivityType.BIKING,
    _ => HealthWorkoutActivityType.OTHER,
  };

  @override
  Future<bool> writeActivity(HealthActivity a) async {
    try {
      await _ready();
      return await _health.writeWorkoutData(
        activityType: _type(a.sport),
        start: a.start,
        end: a.end,
        totalDistance: a.meters > 0 ? a.meters.round() : null,
        totalEnergyBurned: a.calories > 0 ? a.calories : null,
        title: a.name,
        clientRecordId: 'aawara-${a.id}',
      );
    } catch (_) {
      return false;
    }
  }

  @override
  Future<List<(DateTime, int)>> heartRate(DateTime from, DateTime to) async {
    try {
      await _ready();
      final points = await _health.getHealthDataFromTypes(
        types: const [HealthDataType.HEART_RATE],
        startTime: from,
        endTime: to,
      );
      return [
        for (final p in points)
          if (p.value is NumericHealthValue)
            (p.dateFrom, (p.value as NumericHealthValue).numericValue.round()),
      ]..sort((a, b) => a.$1.compareTo(b.$1));
    } catch (_) {
      return const [];
    }
  }
}
