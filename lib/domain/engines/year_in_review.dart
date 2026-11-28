import '../../core/utils/geo.dart';
import 'progress_engine.dart';

/// A place you often started from.
class YearPlace {
  const YearPlace({
    required this.lat,
    required this.lon,
    required this.count,
    required this.latestActivityId,
  });

  final double lat;
  final double lon;
  final int count;

  /// The most recent activity that started here, to draw its track.
  final String latestActivityId;
}

/// One calendar year of activities.
class YearStats {
  const YearStats({
    required this.year,
    required this.count,
    required this.distanceMeters,
    required this.moving,
    required this.elevationGain,
    required this.activeDays,
    required this.perMonthMeters,
    required this.bestMonth,
    required this.longest,
    required this.prs,
    required this.trophies,
    required this.places,
  });

  final int year;
  final int count;
  final double distanceMeters;
  final Duration moving;
  final double elevationGain;
  final int activeDays;

  /// Metres per month; index 0 is January.
  final List<double> perMonthMeters;

  /// The month with the most distance (its 1st) and that distance.
  final (DateTime, double)? bestMonth;

  /// The longest activity: id and metres.
  final (String, double)? longest;

  /// PRs set this year (date, label, seconds), newest first.
  final List<(DateTime, String, int)> prs;

  /// Trophies earned this year (date, title), newest first.
  final List<(DateTime, String)> trophies;

  /// Up to three places you started from most, busiest first.
  final List<YearPlace> places;
}

abstract final class YearInReview {
  /// Starts within this of a place's centre belong to it.
  static const placeRadius = 1000.0;

  static YearStats? compute({
    required int year,
    required List<ActivityFacts> facts,
    required List<(DateTime, String, int)> prs,
    required List<(DateTime, String)> trophies,
    required List<(String, double, double, DateTime)> starts,
  }) {
    bool inYear(DateTime d) => d.year == year;
    final mine = [
      for (final f in facts)
        if (inYear(f.startedAt)) f,
    ];
    if (mine.isEmpty) return null;

    final perMonth = List<double>.filled(12, 0);
    final days = <DateTime>{};
    var distance = 0.0, climb = 0.0;
    var moving = Duration.zero;
    ActivityFacts? longest;
    for (final f in mine) {
      distance += f.distanceMeters;
      climb += f.elevationGain;
      moving += f.moving;
      perMonth[f.startedAt.month - 1] += f.distanceMeters;
      days.add(DateTime(f.startedAt.year, f.startedAt.month, f.startedAt.day));
      if (longest == null || f.distanceMeters > longest.distanceMeters) {
        longest = f;
      }
    }
    var best = 0;
    for (var m = 1; m < 12; m++) {
      if (perMonth[m] > perMonth[best]) best = m;
    }

    return YearStats(
      year: year,
      count: mine.length,
      distanceMeters: distance,
      moving: moving,
      elevationGain: climb,
      activeDays: days.length,
      perMonthMeters: perMonth,
      bestMonth: perMonth[best] > 0
          ? (DateTime(year, best + 1), perMonth[best])
          : null,
      longest: longest?.id == null
          ? null
          : (longest!.id!, longest.distanceMeters),
      prs: [
        for (final p in prs)
          if (inYear(p.$1)) p,
      ]..sort((a, b) => b.$1.compareTo(a.$1)),
      trophies: [
        for (final t in trophies)
          if (inYear(t.$1)) t,
      ]..sort((a, b) => b.$1.compareTo(a.$1)),
      places: _places([
        for (final s in starts)
          if (inYear(s.$4)) s,
      ]),
    );
  }

  /// Years that have activities, newest first.
  static List<int> years(List<ActivityFacts> facts) =>
      {for (final f in facts) f.startedAt.year}.toList()
        ..sort((a, b) => b.compareTo(a));

  static List<YearPlace> _places(List<(String, double, double, DateTime)> s) {
    final sorted = [...s]..sort((a, b) => a.$4.compareTo(b.$4));
    final clusters = <_Cluster>[];
    for (final (id, lat, lon, at) in sorted) {
      _Cluster? home;
      for (final c in clusters) {
        if (Geo.distance(c.lat, c.lon, lat, lon) <= placeRadius) {
          home = c;
          break;
        }
      }
      if (home == null) {
        clusters.add(_Cluster(lat, lon, id, at));
      } else {
        home.add(lat, lon, id, at);
      }
    }
    clusters.sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : b.latest.compareTo(a.latest);
    });
    return [
      for (final c in clusters.take(3))
        YearPlace(
          lat: c.lat,
          lon: c.lon,
          count: c.count,
          latestActivityId: c.latestId,
        ),
    ];
  }
}

class _Cluster {
  _Cluster(this.lat, this.lon, this.latestId, this.latest);

  double lat;
  double lon;
  int count = 1;
  String latestId;
  DateTime latest;

  void add(double la, double lo, String id, DateTime at) {
    count++;
    lat += (la - lat) / count;
    lon += (lo - lon) / count;
    if (!at.isBefore(latest)) {
      latest = at;
      latestId = id;
    }
  }
}
