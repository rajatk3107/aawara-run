import 'sport.dart';

/// Optional label describing what kind of session an activity was.
enum ActivityTag {
  race('race', 'Race'),
  longRun('long_run', 'Long Run'),
  workout('workout', 'Workout'),
  recovery('recovery', 'Recovery'),
  commute('commute', 'Commute'),
  treadmill('treadmill', 'Treadmill'),
  withPet('with_pet', 'With Pet'),
  withKid('with_kid', 'With Kid'),
  forACause('for_a_cause', 'For a Cause');

  const ActivityTag(this.id, this.label);

  final String id;
  final String label;

  static ActivityTag? fromId(String? id) {
    for (final t in values) {
      if (t.id == id) return t;
    }
    return null;
  }
}

/// The user-editable part of an activity: everything on the Save / Edit
/// screen. Recorded statistics live elsewhere and are never edited here.
class ActivityDetails {
  const ActivityDetails({
    required this.name,
    required this.sport,
    this.description,
    this.privateNotes,
    this.tag,
    this.perceivedEffort,
    this.gearId,
    this.hideStartMeters = 0,
    this.hideEndMeters = 0,
  });

  static const int minEffort = 1;
  static const int maxEffort = 10;
  static const double maxHideMeters = 1000;

  final String name;
  final SportType sport;
  final String? description;

  /// Only the owner sees these; never drawn on share images.
  final String? privateNotes;
  final ActivityTag? tag;

  /// 1 (very easy) … 10 (all out).
  final int? perceivedEffort;
  final String? gearId;

  /// Metres of route hidden from the start/end on share images.
  final double hideStartMeters;
  final double hideEndMeters;

  /// Throws [ArgumentError] when a value is outside its allowed range.
  void validate() {
    final effort = perceivedEffort;
    if (effort != null && (effort < minEffort || effort > maxEffort)) {
      throw ArgumentError.value(
          effort, 'perceivedEffort', 'must be $minEffort–$maxEffort');
    }
    for (final (field, value) in [
      ('hideStartMeters', hideStartMeters),
      ('hideEndMeters', hideEndMeters),
    ]) {
      if (value < 0 || value > maxHideMeters) {
        throw ArgumentError.value(
            value, field, 'must be 0–${maxHideMeters.toInt()} m');
      }
    }
  }

  ActivityDetails copyWith({
    String? name,
    SportType? sport,
    String? description,
    String? privateNotes,
    ActivityTag? tag,
    int? perceivedEffort,
    String? gearId,
    double? hideStartMeters,
    double? hideEndMeters,
    bool clearDescription = false,
    bool clearPrivateNotes = false,
    bool clearTag = false,
    bool clearEffort = false,
    bool clearGear = false,
  }) {
    return ActivityDetails(
      name: name ?? this.name,
      sport: sport ?? this.sport,
      description: clearDescription ? null : (description ?? this.description),
      privateNotes:
          clearPrivateNotes ? null : (privateNotes ?? this.privateNotes),
      tag: clearTag ? null : (tag ?? this.tag),
      perceivedEffort:
          clearEffort ? null : (perceivedEffort ?? this.perceivedEffort),
      gearId: clearGear ? null : (gearId ?? this.gearId),
      hideStartMeters: hideStartMeters ?? this.hideStartMeters,
      hideEndMeters: hideEndMeters ?? this.hideEndMeters,
    );
  }
}
