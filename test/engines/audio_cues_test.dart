import 'package:aawara_run/domain/engines/audio_cues.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  String? at(AudioCueEngine e, double meters,
          {Duration moving = const Duration(minutes: 5, seconds: 32),
          double pace = 332,
          bool speed = false}) =>
      e.update(
        distanceMeters: meters,
        moving: moving,
        avgPaceSecondsPerKm: pace,
        showsSpeed: speed,
      );

  test('announces each kilometre exactly once', () {
    final e = AudioCueEngine(intervalMeters: 1000);
    final heard = [
      for (final m in [990.0, 1001.0, 1500.0, 2003.0, 2004.0]) at(e, m),
    ];
    expect(heard.whereType<String>().length, 2);
    expect(heard[1], startsWith('1 kilometre.'));
    expect(heard[3], startsWith('2 kilometres.'));
  });

  test('half-kilometre interval says 0.5 kilometres', () {
    final e = AudioCueEngine(intervalMeters: 500);
    expect(at(e, 501), startsWith('0.5 kilometres.'));
  });

  test('phrase includes time and average pace', () {
    final e = AudioCueEngine(intervalMeters: 1000);
    final p = at(e, 1000)!;
    expect(p, contains('Time 5 minutes 32 seconds.'));
    expect(p, contains('Average pace 5 minutes 32 seconds per kilometre.'));
    expect(p, isNot(contains('hours')));
  });

  test('hours are spoken when the time is over an hour', () {
    final e = AudioCueEngine(intervalMeters: 1000);
    final p = at(e, 1000, moving: const Duration(hours: 1, minutes: 2, seconds: 3))!;
    expect(p, contains('Time 1 hour 2 minutes 3 seconds.'));
  });

  test('miles mode announces miles and pace per mile', () {
    final e = AudioCueEngine(intervalMeters: 1609.344, useMiles: true);
    final p = at(e, 1610)!;
    expect(p, startsWith('1 mile.'));
    expect(p, contains('per mile.'));
  });

  test('speed sports announce speed instead of pace', () {
    final e = AudioCueEngine(intervalMeters: 1000);
    final p = at(e, 1000, pace: 180, speed: true)!; // 3:00/km = 20 km/h
    expect(p, contains('Average speed 20.0 kilometres per hour.'));
    expect(p, isNot(contains('pace')));
  });

  test('interval 0 never announces', () {
    final e = AudioCueEngine(intervalMeters: 0);
    expect(at(e, 5000), isNull);
  });

  test('reset starts counting again', () {
    final e = AudioCueEngine(intervalMeters: 1000);
    at(e, 1200);
    e.reset();
    expect(at(e, 1200), isNotNull);
  });

  test('status phrases', () {
    expect(statusPhrase(RecordingStatus.started), 'Activity started');
    expect(statusPhrase(RecordingStatus.paused), 'Activity paused');
    expect(statusPhrase(RecordingStatus.autoPaused), 'Auto paused');
    expect(statusPhrase(RecordingStatus.resumed), 'Activity resumed');
    expect(statusPhrase(RecordingStatus.finished), 'Activity finished');
  });
}
