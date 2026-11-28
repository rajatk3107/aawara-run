import '../../application/run_controller.dart';
import '../maps/tile_sources.dart';
import '../database/app_database.dart';

/// Persists user preferences in the local database.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const _kUseMiles = 'use_miles';
  static const _kAutoLoop = 'auto_loop_detection';
  static const _kLoopRadius = 'loop_radius_meters';
  static const _kVoice = 'voice_announcements';
  static const _kMilestoneNotifications = 'milestone_notifications';
  static const _kCustomPrDistances = 'custom_pr_distances';
  static const _kOnboarded = 'onboarded';
  static const _kMapStyle = 'map_style';
  static const _kUseOnlineMaps = 'use_online_maps';
  static const _kAutoPauseRun = 'auto_pause_run';
  static const _kAutoPauseRide = 'auto_pause_ride';
  static const _kAudioCueInterval = 'audio_cue_interval';
  static const _kAnnounceStatus = 'announce_status';
  static const _kKeepScreenOn = 'keep_screen_on';
  static const _kThresholdPace = 'threshold_pace';
  static const _kMaxHr = 'max_heart_rate';
  static const _kRestHr = 'resting_heart_rate';
  static const _kSensorId = 'hr_sensor_id';
  static const _kSensorName = 'hr_sensor_name';
  static const _kHealthWrite = 'health_connect_write';
  static const _kWeekly = 'weekly_summary';

  Future<Map<String, String>> _all() async {
    final rows = await _db.select(_db.userSettings).get();
    return {for (final r in rows) r.key: r.value};
  }

  Future<void> _set(String key, String value) async {
    await _db
        .into(_db.userSettings)
        .insertOnConflictUpdate(
          UserSettingsCompanion.insert(key: key, value: value),
        );
  }

  Future<RunSettings> load() async {
    final map = await _all();
    final custom = (map[_kCustomPrDistances] ?? '')
        .split(',')
        .where((s) => s.trim().isNotEmpty)
        .map(double.parse)
        .toList();

    return RunSettings(
      useMiles: map[_kUseMiles] == 'true',
      autoLoopDetection: map[_kAutoLoop] != 'false',
      loopRadiusMeters: double.tryParse(map[_kLoopRadius] ?? '') ?? 20,
      voiceAnnouncements: map[_kVoice] == 'true',
      milestoneNotifications: map[_kMilestoneNotifications] != 'false',
      customPrDistances: custom,
      mapStyle: MapStyle.values.firstWhere(
        (s) => s.name == map[(_kMapStyle)],
        orElse: () => MapStyle.dark,
      ),
      useOnlineMaps: map[_kUseOnlineMaps] != 'false',
      autoPauseRun: map[_kAutoPauseRun] == 'true',
      autoPauseRide: map[_kAutoPauseRide] != 'false',
      audioCueIntervalMeters:
          double.tryParse(map[_kAudioCueInterval] ?? '') ?? 1000,
      announceStatus: map[_kAnnounceStatus] != 'false',
      keepScreenOn: map[_kKeepScreenOn] != 'false',
      thresholdPaceOverride: double.tryParse(map[_kThresholdPace] ?? ''),
      maxHeartRate: int.tryParse(map[_kMaxHr] ?? ''),
      restingHeartRate: int.tryParse(map[_kRestHr] ?? ''),
      hrSensorId: (map[_kSensorId] ?? '').isEmpty ? null : map[_kSensorId],
      hrSensorName: (map[_kSensorName] ?? '').isEmpty
          ? null
          : map[_kSensorName],
      healthConnectWrite: map[_kHealthWrite] == 'true',
      weeklySummary: map[_kWeekly] == 'true',
    );
  }

  Future<void> save(RunSettings settings) async {
    await _set(_kUseMiles, settings.useMiles.toString());
    await _set(_kAutoLoop, settings.autoLoopDetection.toString());
    await _set(_kLoopRadius, settings.loopRadiusMeters.toString());
    await _set(_kVoice, settings.voiceAnnouncements.toString());
    await _set(
      _kMilestoneNotifications,
      settings.milestoneNotifications.toString(),
    );
    await _set(_kCustomPrDistances, settings.customPrDistances.join(','));
    await _set(_kMapStyle, settings.mapStyle.name);
    await _set(_kUseOnlineMaps, settings.useOnlineMaps.toString());
    await _set(_kAutoPauseRun, settings.autoPauseRun.toString());
    await _set(_kAutoPauseRide, settings.autoPauseRide.toString());
    await _set(_kAudioCueInterval, settings.audioCueIntervalMeters.toString());
    await _set(_kAnnounceStatus, settings.announceStatus.toString());
    await _set(_kKeepScreenOn, settings.keepScreenOn.toString());
    await _set(
      _kThresholdPace,
      settings.thresholdPaceOverride?.toString() ?? '',
    );
    await _set(_kMaxHr, settings.maxHeartRate?.toString() ?? '');
    await _set(_kRestHr, settings.restingHeartRate?.toString() ?? '');
    await _set(_kSensorId, settings.hrSensorId ?? '');
    await _set(_kSensorName, settings.hrSensorName ?? '');
    await _set(_kHealthWrite, settings.healthConnectWrite.toString());
    await _set(_kWeekly, settings.weeklySummary.toString());
  }

  Future<bool> isOnboarded() async {
    final map = await _all();
    return map[_kOnboarded] == 'true';
  }

  Future<void> setOnboarded() => _set(_kOnboarded, 'true');
}
