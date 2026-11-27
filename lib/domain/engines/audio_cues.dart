/// Moments in a recording that can be announced.
enum RecordingStatus { started, paused, autoPaused, resumed, finished }

/// Spoken text for a change in recording state.
String statusPhrase(RecordingStatus s) => switch (s) {
      RecordingStatus.started => 'Activity started',
      RecordingStatus.paused => 'Activity paused',
      RecordingStatus.autoPaused => 'Auto paused',
      RecordingStatus.resumed => 'Activity resumed',
      RecordingStatus.finished => 'Activity finished',
    };

/// Decides when to speak a distance cue and what to say.
///
/// Each multiple of [intervalMeters] is announced once, the first time the
/// distance reaches it. An interval of 0 turns cues off.
class AudioCueEngine {
  AudioCueEngine({required this.intervalMeters, this.useMiles = false});

  final double intervalMeters;
  final bool useMiles;

  static const double _mile = 1609.344;
  int _announced = 0;

  void reset() => _announced = 0;

  String? update({
    required double distanceMeters,
    required Duration moving,
    required double avgPaceSecondsPerKm,
    required bool showsSpeed,
  }) {
    if (intervalMeters <= 0) return null;
    final count = (distanceMeters / intervalMeters).floor();
    if (count <= _announced) return null;
    _announced = count;

    final unitMeters = useMiles ? _mile : 1000.0;
    final amount = count * intervalMeters / unitMeters;
    final singular = useMiles ? 'mile' : 'kilometre';
    final plural = useMiles ? 'miles' : 'kilometres';
    final parts = <String>[
      '${_number(amount)} ${amount == 1 ? singular : plural}.',
      'Time ${_spokenDuration(moving)}.',
    ];

    if (avgPaceSecondsPerKm > 0) {
      if (showsSpeed) {
        final kmh = 3600 / avgPaceSecondsPerKm;
        final speed = useMiles ? kmh * 1000 / _mile : kmh;
        parts.add('Average speed ${speed.toStringAsFixed(1)} '
            '${useMiles ? 'miles' : 'kilometres'} per hour.');
      } else {
        final perUnit = avgPaceSecondsPerKm * unitMeters / 1000;
        parts.add('Average pace '
            '${_spokenDuration(Duration(seconds: perUnit.round()))} '
            'per $singular.');
      }
    }
    return parts.join(' ');
  }

  static String _number(double v) {
    final rounded = (v * 10).round() / 10;
    return rounded == rounded.roundToDouble()
        ? rounded.toInt().toString()
        : rounded.toStringAsFixed(1);
  }

  static String _spokenDuration(Duration d) {
    String unit(int n, String word) => '$n $word${n == 1 ? '' : 's'}';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    return [
      if (h > 0) unit(h, 'hour'),
      unit(m, 'minute'),
      unit(s, 'second'),
    ].join(' ');
  }
}
