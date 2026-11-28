import '../models/distances.dart';
import 'progress_engine.dart';

/// A weekly summary notification, ready to schedule.
class WeeklyMessage {
  const WeeklyMessage({
    required this.fireAt,
    required this.title,
    required this.body,
  });

  final DateTime fireAt;
  final String title;
  final String body;
}

/// "Last week: 4 runs, 23.5 km, +12% vs the week before", for the next
/// Monday at 08:00. Weeks run Monday to Sunday, local time.
abstract final class WeeklySummary {
  static const hour = 8;

  static WeeklyMessage? compute(
    List<ActivityFacts> facts, {
    required DateTime now,
    bool useMiles = false,
  }) {
    final fire = nextFire(now);
    final weekEnd = DateTime(fire.year, fire.month, fire.day);
    final weekStart = DateTime(weekEnd.year, weekEnd.month, weekEnd.day - 7);
    final prevStart = DateTime(weekEnd.year, weekEnd.month, weekEnd.day - 14);

    bool inRange(ActivityFacts f, DateTime from, DateTime to) =>
        !f.startedAt.isBefore(from) && f.startedAt.isBefore(to);
    final last = [
      for (final f in facts)
        if (inRange(f, weekStart, weekEnd)) f,
    ];
    final prev = [
      for (final f in facts)
        if (inRange(f, prevStart, weekStart)) f,
    ];
    if (last.isEmpty && prev.isEmpty) return null;

    double meters(List<ActivityFacts> fs) =>
        fs.fold(0.0, (s, f) => s + f.distanceMeters);
    String dist(double m) {
      final unit = useMiles ? Distances.mile : 1000.0;
      return '${(m / unit).toStringAsFixed(1)} ${useMiles ? 'mi' : 'km'}';
    }

    final lastM = meters(last), prevM = meters(prev);
    final String body;
    if (last.isEmpty) {
      body =
          'No activities last week (${dist(prevM)} the week before). '
          'Time for a run?';
    } else {
      final runs = last.every((f) => f.sport.countsTowardRunRecords);
      final noun = runs
          ? (last.length == 1 ? 'run' : 'runs')
          : (last.length == 1 ? 'activity' : 'activities');
      final parts = ['${last.length} $noun', dist(lastM)];
      if (prevM > 0) {
        final pct = ((lastM - prevM) / prevM * 100).round();
        parts.add('${pct >= 0 ? '+' : ''}$pct% vs the week before');
      }
      body = 'Last week: ${parts.join(', ')}';
    }
    return WeeklyMessage(fireAt: fire, title: 'Your week', body: body);
  }

  /// The next Monday 08:00 after [now] (today, if it's Monday before 08:00).
  static DateTime nextFire(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final toMonday = (DateTime.monday - today.weekday) % 7;
    var fire = DateTime(today.year, today.month, today.day + toMonday, hour);
    if (!fire.isAfter(now)) {
      fire = DateTime(fire.year, fire.month, fire.day + 7, hour);
    }
    return fire;
  }
}
