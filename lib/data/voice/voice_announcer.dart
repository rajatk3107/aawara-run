import 'package:flutter_tts/flutter_tts.dart';

import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart';

/// Local text-to-speech for milestone announcements.
///
/// Uses the platform TTS engine, so it works with no network access.
///
/// The engine is created lazily: constructing `FlutterTts` touches a platform
/// channel, which must not happen unless voice is actually enabled (and never
/// in a headless test).
class VoiceAnnouncer {
  VoiceAnnouncer({FlutterTts Function()? factory})
      : _factory = factory ?? FlutterTts.new;

  final FlutterTts Function() _factory;
  FlutterTts? _tts;
  bool _ready = false;
  bool _enabled = false;

  bool get enabled => _enabled;

  Future<void> configure({required bool enabled}) async {
    _enabled = enabled;
    if (!enabled) {
      await stop();
      return;
    }
    if (_ready) return;

    try {
      final tts = _tts ??= _factory();
      await tts.setLanguage('en-US');
      await tts.setSpeechRate(0.5);
      await tts.setVolume(1.0);
      await tts.setPitch(1.0);
      _ready = true;
    } catch (_) {
      // TTS is optional; a missing engine must never break recording.
      _ready = false;
    }
  }

  /// Announces a milestone crossing.
  Future<void> announceMilestone(
    Milestone milestone, {
    bool useMiles = false,
  }) async {
    if (!_enabled || !_ready) return;

    final distance = milestone.label
        .replaceAll('MI', ' mile')
        .replaceAll('K', ' kilometre');
    final time = Fmt.duration(milestone.moving);

    final message = milestone.isPersonalRecord
        ? '$distance in $time. New personal record!'
        : '$distance in $time.';

    try {
      await _tts?.stop();
      await _tts?.speak(message);
    } catch (_) {
      // Ignore playback failures.
    }
  }

  Future<void> announceLoop(Loop loop) async {
    if (!_enabled || !_ready) return;
    try {
      await _tts?.stop();
      await _tts?.speak(
        'Loop ${loop.index} complete. '
        '${Fmt.distance(loop.distanceMeters)} kilometres '
        'in ${Fmt.duration(loop.duration)}.',
      );
    } catch (_) {}
  }

  /// Speaks arbitrary text (distance cues, status changes).
  Future<void> speak(String text) async {
    if (!_enabled || !_ready) return;
    try {
      await _tts?.stop();
      await _tts?.speak(text);
    } catch (_) {
      // Ignore playback failures.
    }
  }

  Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
