import 'activity_details.dart';
import 'sport.dart';

/// Distance ranges: 5 / 10 / 21 km, or 3 / 6 / 13 mi for miles.
enum DistanceBand {
  any,
  under5,
  from5to10,
  from10to21,
  over21;

  static const double _mile = 1609.344;

  /// The three boundaries in metres for the unit.
  static List<double> _edges(bool useMiles) => useMiles
      ? const [3 * _mile, 6 * _mile, 13 * _mile]
      : const [5000, 10000, 21000];

  String labelFor({bool useMiles = false}) {
    final u = useMiles ? 'mi' : 'km';
    final (a, b, c) = useMiles ? (3, 6, 13) : (5, 10, 21);
    return switch (this) {
      any => 'Any distance',
      under5 => 'Under $a $u',
      from5to10 => '$a–$b $u',
      from10to21 => '$b–$c $u',
      over21 => '$c $u+',
    };
  }

  bool contains(double meters, {bool useMiles = false}) {
    final e = _edges(useMiles);
    return switch (this) {
      any => true,
      under5 => meters < e[0],
      from5to10 => meters >= e[0] && meters < e[1],
      from10to21 => meters >= e[1] && meters < e[2],
      over21 => meters >= e[2],
    };
  }
}

enum DateWindow {
  any('Any time'),
  thisMonth('This month'),
  last3Months('Last 3 months'),
  thisYear('This year');

  const DateWindow(this.label);
  final String label;

  /// Inclusive start of the window, or null for any time.
  DateTime? startFor(DateTime now) => switch (this) {
        any => null,
        thisMonth => DateTime(now.year, now.month),
        last3Months => DateTime(now.year, now.month - 2),
        thisYear => DateTime(now.year),
      };
}

/// Search text plus sport, distance, date and tag filters for the
/// activities list. Every part must match.
class ActivityFilter {
  const ActivityFilter({
    this.query = '',
    this.sport,
    this.distance = DistanceBand.any,
    this.date = DateWindow.any,
    this.tag,
  });

  final String query;
  final SportType? sport;
  final DistanceBand distance;
  final DateWindow date;
  final ActivityTag? tag;

  bool get isActive =>
      query.trim().isNotEmpty ||
      sport != null ||
      distance != DistanceBand.any ||
      date != DateWindow.any ||
      tag != null;

  bool matches({
    required String name,
    String? description,
    required SportType sport,
    required double distanceMeters,
    required DateTime startedAt,
    ActivityTag? tag,
    required DateTime now,
    bool useMiles = false,
  }) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !name.toLowerCase().contains(q) &&
        !(description?.toLowerCase().contains(q) ?? false)) {
      return false;
    }
    if (this.sport != null && sport != this.sport) return false;
    if (this.tag != null && tag != this.tag) return false;
    if (!distance.contains(distanceMeters, useMiles: useMiles)) return false;
    final from = date.startFor(now);
    if (from != null && startedAt.isBefore(from)) return false;
    return true;
  }

  ActivityFilter copyWith({
    String? query,
    SportType? sport,
    bool clearSport = false,
    DistanceBand? distance,
    DateWindow? date,
    ActivityTag? tag,
    bool clearTag = false,
  }) =>
      ActivityFilter(
        query: query ?? this.query,
        sport: clearSport ? null : sport ?? this.sport,
        distance: distance ?? this.distance,
        date: date ?? this.date,
        tag: clearTag ? null : tag ?? this.tag,
      );
}
