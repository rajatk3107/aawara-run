import 'activity_details.dart';
import 'sport.dart';

enum DistanceBand {
  any('Any distance'),
  under5('Under 5 km'),
  from5to10('5–10 km'),
  from10to21('10–21 km'),
  over21('21 km+');

  const DistanceBand(this.label);
  final String label;

  bool contains(double meters) => switch (this) {
        any => true,
        under5 => meters < 5000,
        from5to10 => meters >= 5000 && meters < 10000,
        from10to21 => meters >= 10000 && meters < 21000,
        over21 => meters >= 21000,
      };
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
  }) {
    final q = query.trim().toLowerCase();
    if (q.isNotEmpty &&
        !name.toLowerCase().contains(q) &&
        !(description?.toLowerCase().contains(q) ?? false)) {
      return false;
    }
    if (this.sport != null && sport != this.sport) return false;
    if (this.tag != null && tag != this.tag) return false;
    if (!distance.contains(distanceMeters)) return false;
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
