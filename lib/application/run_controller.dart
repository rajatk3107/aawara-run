import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/formatters.dart';
import '../../data/repositories/activity_repository.dart';
import '../../data/location/device_location_source.dart';
import '../../data/repositories/pr_repository.dart';
import '../../data/voice/voice_announcer.dart';
import '../../domain/engines/audio_cues.dart';
import '../../domain/engines/auto_pause.dart';
import '../../domain/engines/gps_filter.dart';
import '../../domain/engines/loop_detector.dart';
import '../../domain/engines/milestone_engine.dart';
import '../../domain/engines/pr_engine.dart';
import '../../domain/engines/splits_engine.dart';
import '../../domain/engines/track_builder.dart';
import '../../domain/models/activity.dart';
import '../../data/maps/tile_sources.dart';
import '../../domain/models/distances.dart';
import '../../domain/models/activity_details.dart';
import '../../domain/models/activity_naming.dart';
import '../../domain/models/gps_point.dart';
import '../../domain/models/sport.dart';
import '../domain/engines/daniels.dart';
import '../domain/engines/workout_cues.dart';
import '../domain/engines/route_follower.dart';
import '../domain/engines/workout_session.dart';
import '../domain/models/saved_route.dart';
import '../domain/models/workout.dart';
import '../../data/repositories/segment_repository.dart';
import '../../data/device/heart_rate_sensor.dart';

/// Where the run controller gets its GPS samples from.
///
/// Abstracted so tests and the simulator can drive the engine without a
/// platform channel.
abstract class LocationSource {
  Stream<GpsPoint> get stream;
  Future<void> start();
  Future<void> stop();
}

/// Emits a scripted route — used by the in-app demo mode and by tests.
class SimulatedLocationSource implements LocationSource {
  SimulatedLocationSource({
    required this.points,
    this.interval = const Duration(milliseconds: 120),
  });

  final List<GpsPoint> points;
  final Duration interval;
  final _controller = StreamController<GpsPoint>.broadcast();
  Timer? _timer;
  int _index = 0;

  @override
  Stream<GpsPoint> get stream => _controller.stream;

  @override
  Future<void> start() async {
    _timer?.cancel();
    _index = 0;
    _timer = Timer.periodic(interval, (t) {
      if (_index >= points.length) {
        t.cancel();
        return;
      }
      _controller.add(points[_index++]);
    });
  }

  @override
  Future<void> stop() async {
    _timer?.cancel();
    _timer = null;
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}

/// Settings that affect recording behaviour.
class RunSettings {
  const RunSettings({
    this.useMiles = false,
    this.autoLoopDetection = true,
    this.loopRadiusMeters = 20,
    this.voiceAnnouncements = false,
    this.milestoneNotifications = true,
    this.customPrDistances = const [],
    this.mapStyle = MapStyle.dark,
    this.useOnlineMaps = true,
    this.autoPauseRun = false,
    this.autoPauseRide = true,
    this.audioCueIntervalMeters = 1000,
    this.announceStatus = true,
    this.keepScreenOn = true,
    this.thresholdPaceOverride,
    this.maxHeartRate,
    this.restingHeartRate,
    this.hrSensorId,
    this.hrSensorName,
    this.healthConnectWrite = false,
    this.weeklySummary = false,
  });

  final bool useMiles;
  final bool autoLoopDetection;
  final double loopRadiusMeters;
  final bool voiceAnnouncements;
  final bool milestoneNotifications;
  final List<double> customPrDistances;

  /// Basemap style for the route map.
  final MapStyle mapStyle;

  /// When false the map always uses the offline coordinate renderer.
  final bool useOnlineMaps;

  /// Pause automatically when you stop (runs, walks, hikes).
  final bool autoPauseRun;

  /// Pause automatically when you stop (rides).
  final bool autoPauseRide;

  /// Spoken distance cue every N metres; 0 turns cues off.
  final double audioCueIntervalMeters;

  /// Speak start / pause / resume / finish.
  final bool announceStatus;

  /// Keep the screen awake while a recording is live or paused.
  final bool keepScreenOn;

  /// Threshold pace (seconds per km) set by hand; null means use the one
  /// worked out from your fitness.
  final double? thresholdPaceOverride;

  /// Set by hand; null means work it out (highest seen, else 190 / 60).
  final int? maxHeartRate;
  final int? restingHeartRate;

  /// The paired Bluetooth heart-rate sensor; null when none.
  final String? hrSensorId;
  final String? hrSensorName;

  /// Send each saved run to Health Connect.
  final bool healthConnectWrite;

  /// A Monday-morning notification with last week's totals.
  final bool weeklySummary;

  RunSettings copyWith({
    bool? useMiles,
    bool? autoLoopDetection,
    double? loopRadiusMeters,
    bool? voiceAnnouncements,
    bool? milestoneNotifications,
    List<double>? customPrDistances,
    MapStyle? mapStyle,
    bool? useOnlineMaps,
    bool? autoPauseRun,
    bool? autoPauseRide,
    double? audioCueIntervalMeters,
    bool? announceStatus,
    bool? keepScreenOn,
    double? thresholdPaceOverride,
    bool clearThresholdOverride = false,
    int? maxHeartRate,
    int? restingHeartRate,
    String? hrSensorId,
    String? hrSensorName,
    bool forgetSensor = false,
    bool? healthConnectWrite,
    bool? weeklySummary,
  }) {
    return RunSettings(
      useMiles: useMiles ?? this.useMiles,
      autoLoopDetection: autoLoopDetection ?? this.autoLoopDetection,
      loopRadiusMeters: loopRadiusMeters ?? this.loopRadiusMeters,
      voiceAnnouncements: voiceAnnouncements ?? this.voiceAnnouncements,
      milestoneNotifications:
          milestoneNotifications ?? this.milestoneNotifications,
      customPrDistances: customPrDistances ?? this.customPrDistances,
      mapStyle: mapStyle ?? this.mapStyle,
      useOnlineMaps: useOnlineMaps ?? this.useOnlineMaps,
      autoPauseRun: autoPauseRun ?? this.autoPauseRun,
      autoPauseRide: autoPauseRide ?? this.autoPauseRide,
      audioCueIntervalMeters:
          audioCueIntervalMeters ?? this.audioCueIntervalMeters,
      announceStatus: announceStatus ?? this.announceStatus,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      thresholdPaceOverride: clearThresholdOverride
          ? null
          : thresholdPaceOverride ?? this.thresholdPaceOverride,
      maxHeartRate: maxHeartRate ?? this.maxHeartRate,
      restingHeartRate: restingHeartRate ?? this.restingHeartRate,
      hrSensorId: forgetSensor ? null : hrSensorId ?? this.hrSensorId,
      hrSensorName: forgetSensor ? null : hrSensorName ?? this.hrSensorName,
      healthConnectWrite: healthConnectWrite ?? this.healthConnectWrite,
      weeklySummary: weeklySummary ?? this.weeklySummary,
    );
  }
}

/// Events emitted for the UI to react to (banners, TTS, notifications).
sealed class RunEvent {
  const RunEvent();
}

class MilestoneReached extends RunEvent {
  const MilestoneReached(this.milestone);
  final Milestone milestone;
}

class LoopCompleted extends RunEvent {
  const LoopCompleted(this.loop);
  final Loop loop;
}

class LapCompleted extends RunEvent {
  const LapCompleted(this.lap);
  final Lap lap;
}

class NewPersonalRecord extends RunEvent {
  const NewPersonalRecord(this.record);
  final PersonalRecord record;
}

/// Orchestrates a single recording session.
///
/// Owns the GPS filter, track builder, and every analytics engine. The UI only
/// reads [stats] and listens to [events]; it never touches GPS directly.
class RunController extends ChangeNotifier {
  RunController({
    required ActivityRepository activities,
    required PrRepository prs,
    RunSettings settings = const RunSettings(),
    VoiceAnnouncer? voice,
    SegmentRepository? segments,
    HeartRateSensor? heartRate,
  }) : _activities = activities,
       _segments = segments,
       _heartRate = heartRate,
       _prs = prs,
       _settings = settings,
       _voice = voice ?? VoiceAnnouncer();

  // ignore_for_file: prefer_initializing_formals
  final ActivityRepository _activities;
  final SegmentRepository? _segments;
  final HeartRateSensor? _heartRate;
  StreamSubscription<int?>? _hrSub;
  int? _bpm;
  DateTime? _bpmAt;

  /// Heart rate for each track point, in step with `_track.points`.
  final List<int?> _hrByPoint = [];

  /// The last reading if it's under 5 s old.
  int? _freshBpm() {
    final at = _bpmAt;
    if (_bpm == null || at == null) return null;
    return DateTime.now().difference(at) <= const Duration(seconds: 5)
        ? _bpm
        : null;
  }

  void _startHeartRate() {
    _hrByPoint.clear();
    _bpm = null;
    _bpmAt = null;
    final id = _settings.hrSensorId;
    final sensor = _heartRate;
    if (id == null || sensor == null) return;
    _hrSub = sensor.connect(id).listen((bpm) {
      _bpm = bpm;
      _bpmAt = DateTime.now();
    });
  }

  Future<void> _stopHeartRate() async {
    final sub = _hrSub;
    _hrSub = null;
    if (sub == null) return;
    await sub.cancel();
    try {
      await _heartRate?.disconnect();
    } catch (_) {}
  }

  final PrRepository _prs;
  final VoiceAnnouncer _voice;

  RunSettings _settings;
  RunSettings get settings => _settings;

  final GpsFilter _filter = GpsFilter();
  final TrackBuilder _track = TrackBuilder();
  final SplitsEngine _splitsEngine = const SplitsEngine();
  final PrEngine _prEngine = PrEngine();
  MilestoneEngine _milestoneEngine = MilestoneEngine();
  LoopDetector _loopDetector = LoopDetector();

  final _events = StreamController<RunEvent>.broadcast();
  Stream<RunEvent> get events => _events.stream;

  LocationSource? _source;
  StreamSubscription<GpsPoint>? _subscription;
  Timer? _ticker;
  Timer? _snapshotTimer;

  String? _activityId;
  DateTime? _startedAt;
  bool _isRecording = false;
  bool _isPaused = false;
  bool _isFinishing = false;

  /// The sport chosen at start time.
  SportType _sport = SportType.run;
  SportType get sport => _sport;

  /// Paused by the auto-pause detector rather than by the runner.
  bool _autoPaused = false;
  bool get isAutoPaused => _autoPaused;

  /// The runner pressed Finish and the Save screen is open. The run stays
  /// recordable (and recoverable) until it is saved or discarded.
  bool _awaitingSave = false;
  bool get isAwaitingSave => _awaitingSave;

  AutoPauseDetector? _autoPause;
  AudioCueEngine? _cues;

  /// Whether automatic loop detection is active for *this* run.
  ///
  /// Chosen at start time and independent of the persisted preference, so a
  /// runner can do a manual-lap session today and an auto-loop session
  /// tomorrow without changing settings.
  bool _autoLoopForRun = true;
  bool get autoLoopForRun => _autoLoopForRun;

  /// Wall-clock time spent paused, subtracted from elapsed.
  Duration _pausedTotal = Duration.zero;
  DateTime? _pausedAt;

  /// Non-null when the run is recording without real GPS (simulated feed or
  /// a permission problem). Surfaced in the UI so the state is never silent.
  String? _sourceWarning;
  String? get sourceWarning => _sourceWarning;

  final List<Lap> _laps = [];
  final List<Loop> _completedLoops = [];
  final List<Milestone> _reachedMilestones = [];
  final List<PersonalRecord> _newPrs = [];
  Map<int, int> _bestTimes = {};

  WorkoutSession? _workout;
  RouteFollower? _follower;
  SavedRoute? _route;
  String? _workoutName;

  double _lastLapMeters = 0;
  Duration _lastLapMoving = Duration.zero;
  double _lastLapElevation = 0;
  DateTime? _lastLapTime;

  LiveStats _stats = LiveStats.idle();
  LiveStats get stats => _stats;

  List<Lap> get laps => List.unmodifiable(_laps);
  List<Loop> get loops => List.unmodifiable(_completedLoops);
  List<Milestone> get milestones => List.unmodifiable(_reachedMilestones);
  List<PersonalRecord> get newPrs => List.unmodifiable(_newPrs);
  String? get activityId => _activityId;
  bool get isRecording => _isRecording;
  bool get isPaused => _isPaused;
  TrackBuilder get track => _track;

  /// Splits completed so far in the current run.
  ///
  /// Recomputed on demand from the live track so the runner can see each
  /// kilometre as it closes, rather than only after finishing.
  List<RunSplit> get liveSplits => const SplitsEngine().compute(
    _track,
    unitMeters: _settings.useMiles ? Distances.mile : 1000,
    unitLabel: _settings.useMiles ? 'mi' : 'km',
  );

  /// Live PR comparisons for the dashboard.
  List<LivePrComparison> get liveComparisons =>
      _prEngine.liveComparisons(_track, _bestTimes, distances: _prDistances());

  void updateSettings(RunSettings settings) {
    _settings = settings;
    // Mid-run, the per-run choice wins: changing the global preference must
    // not switch loop detection on or off underneath the runner.
    _loopDetector.config = _loopDetector.config.copyWith(
      enabled: _isRecording ? _autoLoopForRun : settings.autoLoopDetection,
      radiusMeters: settings.loopRadiusMeters,
    );
    _voice.configure(enabled: settings.voiceAnnouncements);
    notifyListeners();
  }

  Future<void> start(
    LocationSource source, {
    bool? autoLoopDetection,
    SportType sport = SportType.run,
  }) async {
    if (_isRecording) return;

    _sport = sport;
    _autoPaused = false;
    _awaitingSave = false;
    final autoPauseOn = sport.showsSpeed
        ? _settings.autoPauseRide
        : _settings.autoPauseRun;
    _autoPause = autoPauseOn
        ? AutoPauseDetector(
            sport.showsSpeed ? AutoPauseConfig.ride : AutoPauseConfig.run,
          )
        : null;
    _cues = AudioCueEngine(
      intervalMeters: _settings.audioCueIntervalMeters,
      useMiles: _settings.useMiles,
    );

    _autoLoopForRun = autoLoopDetection ?? _settings.autoLoopDetection;

    _activityId = const Uuid().v4();
    _startedAt = DateTime.now();
    _isRecording = true;
    _isPaused = false;
    _isFinishing = false;

    _filter.reset();
    _track.reset();
    _startHeartRate();
    _milestoneEngine = MilestoneEngine();
    _loopDetector = LoopDetector(
      config: LoopConfig(
        enabled: _autoLoopForRun,
        radiusMeters: _settings.loopRadiusMeters,
      ),
    );
    _laps.clear();
    _milestoneEngine.reset();
    _completedLoops.clear();
    _reachedMilestones.clear();
    _newPrs.clear();
    _lastLapMeters = 0;
    _lastLapMoving = Duration.zero;
    _lastLapElevation = 0;
    _lastLapTime = _startedAt;
    _pausedTotal = Duration.zero;
    _pausedAt = null;
    _sourceWarning = null;

    // Switch the UI into the recording state and start the clock *before*
    // any await. Acquiring a GPS fix can block on a permission dialog, and
    // the runner must see the timer running immediately either way.
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _emitStats();

    _bestTimes = await _prs.bestTimes();
    await _voice.configure(enabled: _settings.voiceAnnouncements);
    _announce(RecordingStatus.started);

    _source = source;
    _subscription = source.stream.listen(_onPoint);
    await source.start();

    // A source that failed to start would leave the run recording nothing.
    // Report it rather than showing a frozen screen.
    if (source is DeviceLocationSource) {
      _sourceWarning = source.failureReason;
    }

    // Snapshot every 10 s so a crash or OS kill loses at most a few seconds.
    _snapshotTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => persistActiveSession(),
    );
    _emitStats();
  }

  void _onPoint(GpsPoint point) {
    if (!_isRecording || _isFinishing) return;

    if (_track.startTime == null) {
      _track.start(point.timestamp);
    }

    // Auto-pause watches every fix, including while auto-paused, so it can
    // notice the runner moving again. A manual pause is never auto-resumed.
    final detector = _autoPause;
    if (detector != null && (!_isPaused || _autoPaused) && !_awaitingSave) {
      switch (detector.add(point)) {
        case AutoPauseChange.paused:
          if (!_isPaused) _autoPauseAt(point.timestamp);
        case AutoPauseChange.resumed:
          if (_autoPaused) _autoResumeAt(point.timestamp);
        case AutoPauseChange.none:
          break;
      }
    }

    if (_isPaused) {
      // While paused we keep the position for the map but credit no distance.
      return;
    }

    final result = _filter.add(point);
    if (!result.isAccepted) return;

    final tp = _track.add(
      result.point!,
      creditDistance: result.verdict == GpsVerdict.accepted,
    );
    if (tp == null) return;
    _hrByPoint.add(_freshBpm());

    final follower = _follower;
    if (follower != null) {
      _handleRoute(follower.update(tp.lat, tp.lon, tp.timestamp));
    }

    // Loop origin is the first accepted fix.
    if (!_loopDetector.hasStart) {
      _loopDetector.setStart(tp.lat, tp.lon, at: tp.timestamp);
    }

    final loop = _loopDetector.add(tp);
    if (loop != null) {
      _completedLoops.add(loop);
      _events.add(LoopCompleted(loop));
      _voice.announceLoop(loop);
    }

    final fired = _milestoneEngine.update(_track, bestTimes: _bestTimes);
    for (final m in fired) {
      _reachedMilestones.add(m);
      if (_settings.milestoneNotifications) {
        _events.add(MilestoneReached(m));
      }
      // Distance cues already say "1 kilometre"; only PRs get extra speech.
      if (_settings.audioCueIntervalMeters <= 0 || m.isPersonalRecord) {
        _voice.announceMilestone(m, useMiles: _settings.useMiles);
      }
    }

    _emitStats();
  }

  void _tick() {
    if (!_isRecording) return;
    _emitStats();
  }

  /// Speed over the same recent window as current pace.
  double _currentSpeedKmh() {
    final pace = _track.currentPace();
    if (!pace.isFinite || pace <= 0) return 0;
    return 3600 / pace;
  }

  void _emitStats() {
    final total = _track.distanceMeters;
    final session = _workout;
    if (session != null && !_isPaused && !session.done) {
      _handleWorkout(
        session.update(
          meters: total,
          moving: _track.moving,
          recentPace: _recentPace(),
        ),
      );
    }
    final next = _milestoneEngine.nextMilestone(total);
    final currentSplit = total % 1000.0;

    final lastAccuracy = _track.points.isEmpty
        ? 0.0
        : (_track.points.last.accuracy ?? 0);

    // Elapsed is wall-clock time since start, minus paused intervals. It must
    // tick even when no GPS fix has arrived yet — otherwise the timer appears
    // frozen while the OS acquires a first fix.
    final elapsed = _elapsedNow();

    _stats = LiveStats(
      distanceMeters: total,
      elapsed: elapsed,
      moving: _track.moving,
      currentPaceSecondsPerKm: Fmt.clampPace(_track.currentPace()),
      avgPaceSecondsPerKm: _track.averagePace,
      currentSpeedKmh: _currentSpeedKmh(),
      elevationGain: _track.points.isEmpty
          ? 0
          : _track.points.last.elevationGain,
      accuracy: lastAccuracy,
      quality: lastAccuracy <= 8
          ? GpsQuality.good
          : lastAccuracy <= 18
          ? GpsQuality.fair
          : GpsQuality.poor,
      pointCount: _track.pointCount,
      isPaused: _isPaused,
      isRecording: _isRecording,
      currentSplitMeters: currentSplit,
      nextMilestoneMeters: next.meters,
      nextMilestoneLabel: next.label,
      loopCount: _completedLoops.length,
      lapCount: _laps.length,
      track: _track.points,
      isAutoPaused: _autoPaused,
      sport: _sport,
      workout: _workoutStatus(),
      heartRate: _freshBpm(),
      route: _routeStatus(),
    );

    final cues = _cues;
    if (cues != null && !_isPaused && _voice.enabled) {
      final phrase = cues.update(
        distanceMeters: total,
        moving: _track.moving,
        avgPaceSecondsPerKm: _track.averagePace,
        showsSpeed: _sport.showsSpeed,
      );
      if (phrase != null) unawaited(_voice.speak(phrase));
    }
    notifyListeners();
  }

  /// Wall-clock elapsed time, excluding paused intervals.
  Duration _elapsedNow() {
    final started = _startedAt;
    if (started == null) return Duration.zero;

    final now = DateTime.now();
    var elapsed = now.difference(started) - _pausedTotal;

    // While paused, freeze the clock at the moment the pause began.
    final pausedAt = _pausedAt;
    if (pausedAt != null) {
      elapsed -= now.difference(pausedAt);
    }

    return elapsed.isNegative ? Duration.zero : elapsed;
  }

  /// [announce] is false when Finish pauses the run on the way to the
  /// Save screen, where "Activity paused" would be misleading.
  void pause({bool announce = true}) {
    if (!_isRecording) return;
    if (_isPaused) {
      // Pausing while auto-paused turns it into a manual pause, which only
      // the runner can resume.
      if (_autoPaused) {
        _autoPaused = false;
        _autoPause?.reset();
        _announce(RecordingStatus.paused);
        _emitStats();
      }
      return;
    }
    _isPaused = true;
    _pausedAt = DateTime.now();
    _track.pause(_pausedAt!);
    if (announce) _announce(RecordingStatus.paused);
    _emitStats();
  }

  void _autoPauseAt(DateTime at) {
    _isPaused = true;
    _autoPaused = true;
    _pausedAt = DateTime.now();
    _track.pause(at);
    _announce(RecordingStatus.autoPaused);
    _emitStats();
  }

  void _autoResumeAt(DateTime at) {
    final pausedAt = _pausedAt;
    if (pausedAt != null) {
      _pausedTotal += DateTime.now().difference(pausedAt);
      _pausedAt = null;
    }
    _isPaused = false;
    _autoPaused = false;
    _track.resume(at);
    _announce(RecordingStatus.resumed);
    _emitStats();
  }

  /// Called when the runner presses Finish: pauses and waits for the Save
  /// screen. GPS, the clock and the crash-recovery snapshot keep running,
  /// so nothing is lost if the app is killed before saving.
  void prepareToFinish() {
    if (!_isRecording) return;
    pause(announce: false);
    _awaitingSave = true;
    notifyListeners();
  }

  void _announce(RecordingStatus status) {
    if (!_settings.announceStatus || !_voice.enabled) return;
    unawaited(_voice.speak(statusPhrase(status)));
  }

  void resume() {
    _awaitingSave = false;
    if (!_isRecording || !_isPaused) return;
    _autoPaused = false;
    _autoPause?.reset();
    final pausedAt = _pausedAt;
    if (pausedAt != null) {
      _pausedTotal += DateTime.now().difference(pausedAt);
      _pausedAt = null;
    }
    _isPaused = false;
    _track.resume(DateTime.now());
    _announce(RecordingStatus.resumed);
    _emitStats();
  }

  /// Records a manual lap at the current position.
  void lap() {
    if (!_isRecording || _track.points.isEmpty) return;
    _recordLap();
    _emitStats();
  }

  void _recordLap({ResolvedStep? step}) {
    if (_track.points.isEmpty) return;
    final last = _track.points.last;
    final target = step?.target;
    final lap = Lap(
      index: _laps.length + 1,
      startTime: _lastLapTime ?? last.timestamp,
      endTime: last.timestamp,
      startMeters: _lastLapMeters,
      endMeters: last.cumulativeMeters,
      startLat: last.lat,
      startLon: last.lon,
      endLat: last.lat,
      endLon: last.lon,
      duration: last.moving - _lastLapMoving,
      elevationGain: last.elevationGain - _lastLapElevation,
      label: step == null ? null : lapLabel(step),
      kind: step?.step.kind.name,
      targetFast: target?.$1,
      targetSlow: target?.$2,
    );
    _laps.add(lap);
    _lastLapMeters = last.cumulativeMeters;
    _lastLapMoving = last.moving;
    _lastLapElevation = last.elevationGain;
    _lastLapTime = last.timestamp;
    _events.add(LapCompleted(lap));
  }

  /// Follows [route] from here on: distance to go, and a spoken alert
  /// when you leave it, come back, and reach the end. The run keeps its
  /// own copy, so deleting the route doesn't affect it.
  void followRoute(SavedRoute route) {
    if (!_isRecording || route.points.length < 2) return;
    _follower = RouteFollower(route.points);
    _route = route;
    _emitStats();
  }

  void _handleRoute(List<RouteEvent> events) {
    for (final e in events) {
      _say(switch (e) {
        OffRoute() => 'Off route',
        BackOnRoute() => 'Back on route',
        RouteFinished() => 'Route complete',
      });
    }
  }

  RouteStatus? _routeStatus() {
    final f = _follower;
    final r = _route;
    if (f == null || r == null) return null;
    return RouteStatus(
      name: r.name,
      remaining: f.remaining,
      offRoute: f.offRoute,
      offBy: f.offBy,
      started: f.started,
      finished: f.finished,
      points: r.points,
    );
  }

  /// Runs [workout] from here on: laps at each step, spoken cues and pace
  /// advice against [paces] (none when null).
  void startWorkout(Workout workout, TrainingPaces? paces) {
    if (!_isRecording) return;
    final session = WorkoutSession(workout.resolve(paces));
    _workout = session;
    _workoutName = workout.name;
    // The first step starts here, not at the last lap.
    if (_track.points.isNotEmpty) {
      final last = _track.points.last;
      _lastLapMeters = last.cumulativeMeters;
      _lastLapMoving = last.moving;
      _lastLapElevation = last.elevationGain;
      _lastLapTime = last.timestamp;
    }
    _handleWorkout(
      session.start(meters: _track.distanceMeters, moving: _track.moving),
    );
    _emitStats();
  }

  /// Ends the current workout step now.
  void skipStep() {
    final session = _workout;
    if (session == null || session.done) return;
    _handleWorkout(
      session.skip(meters: _track.distanceMeters, moving: _track.moving),
    );
    _emitStats();
  }

  void _handleWorkout(List<WorkoutEvent> events) {
    final session = _workout;
    if (session == null) return;
    for (final e in events) {
      switch (e) {
        case StepStarted(:final step, :final index):
          if (index > 0) _recordLap(step: session.steps[index - 1]);
          _say(stepPhrase(step));
        case WorkoutDone():
          if (session.steps.isNotEmpty) _recordLap(step: session.steps.last);
          _say(workoutDonePhrase);
        case PaceFeedback(:final tooFast):
          _say(tooFast ? tooFastPhrase : tooSlowPhrase);
      }
    }
  }

  void _say(String text) {
    if (_voice.enabled) unawaited(_voice.speak(text));
  }

  /// Pace over the last 30 s of moving time, or null when too little
  /// ground was covered to tell.
  double? _recentPace() {
    final pts = _track.points;
    if (pts.length < 2) return null;
    final last = pts.last;
    final from = last.moving - const Duration(seconds: 30);
    var i = pts.length - 1;
    while (i > 0 && pts[i - 1].moving >= from) {
      i--;
    }
    final meters = last.cumulativeMeters - pts[i].cumulativeMeters;
    final seconds = (last.moving - pts[i].moving).inMilliseconds / 1000;
    if (meters < 10 || seconds <= 0) return null;
    return seconds / (meters / 1000);
  }

  WorkoutStatus? _workoutStatus() {
    final session = _workout;
    if (session == null) return null;
    final step = session.current;
    final last = session.steps.isEmpty ? null : session.steps.last;
    final shown = step ?? last;
    return WorkoutStatus(
      name: _workoutName ?? 'Workout',
      label: step == null ? 'Done' : stepLabel(step),
      kind: shown?.step.kind.name ?? 'work',
      amount: shown?.step.amount ?? '',
      remainingMeters: session.remainingMeters,
      remainingTime: session.remainingTime,
      isDistance: shown?.step.meters != null,
      progress: session.stepProgress,
      step: (session.index + 1).clamp(1, session.steps.length),
      steps: session.steps.length,
      target: step?.target,
      done: session.done,
    );
  }

  /// Manually records a loop when automatic detection misses.
  void manualLoop() {
    if (!_isRecording || _track.points.isEmpty) return;
    final loop = _loopDetector.recordManual(_track.points.last);
    if (loop != null) {
      _completedLoops.add(loop);
      _events.add(LoopCompleted(loop));
      _emitStats();
    }
  }

  /// Finishes the run, persists everything, and returns the activity id.
  Future<String?> finish({ActivityDetails? details, double? weightKg}) async {
    if (!_isRecording || _isFinishing) return null;
    // Validate first: a throw after _isFinishing is set would leave the run
    // impossible to finish.
    details?.validate();
    _isFinishing = true;

    await _subscription?.cancel();
    await _source?.stop();
    _ticker?.cancel();
    _snapshotTimer?.cancel();
    if (_settings.announceStatus && _voice.enabled) {
      await _voice.speak(statusPhrase(RecordingStatus.finished));
    } else {
      await _voice.stop();
    }

    // The sport can be changed on the Save screen (e.g. a run that turned
    // into a walk); the final choice decides whether running records apply.
    final sport = details?.sport ?? _sport;

    final id = _activityId;
    if (id == null || _track.points.length < 2) {
      _reset();
      return null;
    }

    final endedAt = DateTime.now();
    final kmSplits = _splitsEngine.compute(
      _track,
      unitMeters: 1000,
      unitLabel: 'km',
    );
    final mileSplits = _splitsEngine.compute(
      _track,
      unitMeters: Distances.mile,
      unitLabel: 'mi',
    );

    // Rolling PRs are computed over the whole activity, not per split, and
    // only for running sports.
    final efforts = sport.countsTowardRunRecords
        ? _prEngine.allEfforts(_track, distances: _prDistances())
        : <double, Effort>{};
    // Capture the previous bests before applying, so each effort can be
    // ranked and captioned the way Strava does.
    final previousBests = Map<int, int>.from(_bestTimes);

    final improved = await _prs.applyEfforts(
      activityId: id,
      achievedAt: endedAt,
      efforts: efforts,
    );
    _newPrs
      ..clear()
      ..addAll(improved);
    for (final pr in improved) {
      _events.add(NewPersonalRecord(pr));
    }

    // Rank every effort against the all-time ladder. Ranks are computed from
    // stored history, so a slower run can still place 2nd or 3rd.
    final ranks = await _activities.ranksForEfforts({
      for (final e in efforts.entries) e.key: e.value.seconds,
    });

    final bestEfforts = <BestEffort>[];
    for (final entry in efforts.entries) {
      final meters = entry.key;
      final seconds = entry.value.seconds;
      final prev = previousBests[meters.round()];

      bestEfforts.add(
        BestEffort(
          distanceMeters: meters,
          label: Distances.labelFor(meters),
          seconds: seconds,
          rank: ranks[meters],
          previousBestSeconds: prev,
        ),
      );
    }
    bestEfforts.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));

    // Same wall-clock source as the live display, so the saved activity
    // matches what the runner saw on screen.
    final elapsed = _elapsedNow();

    final summary = ActivitySummary(
      distanceMeters: _track.distanceMeters,
      elapsed: elapsed,
      moving: _track.moving,
      elevationGain: _track.points.isEmpty
          ? 0
          : _track.points.last.elevationGain,
      avgPaceSecondsPerKm: _track.averagePace,
      bestPaceSecondsPerKm: _track.bestPace(),
      avgSpeedKmh: _track.averageSpeedKmh,
      calories: Fmt.calories(
        _track.distanceMeters,
        _track.moving,
        weightKg: weightKg ?? 70,
      ),
      loopCount: _completedLoops.length,
      milestoneCount: _reachedMilestones.length,
      newPrCount: improved.length,
      pointCount: _track.pointCount,
      avgAccuracy: _track.averageAccuracy,
      maxElevation: _track.maxElevation,
      minElevation: _track.minElevation,
      maxSpeedKmh: _track.maxSpeedKmh,
      fastestSplitSecondsPerKm: _fastestSplit(kmSplits),
    );

    final typed = details?.name.trim() ?? '';
    final name = typed.isEmpty ? defaultActivityName(sport, endedAt) : typed;
    final saved = (details ?? ActivityDetails(name: name, sport: sport))
        .copyWith(name: name, sport: sport);

    await _activities.saveCompleted(
      id: id,
      name: name,
      details: saved,
      startedAt: _startedAt!,
      endedAt: endedAt,
      summary: summary,
      track: _track.points,
      kmSplits: kmSplits,
      mileSplits: mileSplits,
      laps: _laps,
      loops: _completedLoops,
      milestones: _reachedMilestones,
      bestEfforts: bestEfforts,
      heartRates: List.of(_hrByPoint),
    );
    await _stopHeartRate();

    try {
      await _segments?.matchActivity(id);
    } catch (_) {
      // Segment times never block saving a run.
    }
    await _activities.clearActiveSession();
    _reset();
    return id;
  }

  /// Fastest complete split, in seconds per kilometre.
  double _fastestSplit(List<RunSplit> splits) {
    // Include partial splits so a short run still reports a real fastest pace
    // instead of zero.
    final usable = splits.where((s) => s.distanceMeters > 100).toList();
    if (usable.isEmpty) return 0;
    return usable
        .map((s) => s.paceSecondsPerKm)
        .reduce((a, b) => a < b ? a : b);
  }

  /// Default PR distances plus any user-configured extras.
  List<PrDistance> _prDistances() {
    final out = <PrDistance>[...Distances.defaultPrDistances];
    final seen = out.map((d) => d.meters.round()).toSet();
    for (final meters in _settings.customPrDistances) {
      if (meters <= 0) continue;
      if (seen.add(meters.round())) {
        out.add(PrDistance(meters, Distances.labelFor(meters)));
      }
    }
    out.sort((a, b) => a.meters.compareTo(b.meters));
    return out;
  }

  /// Discards the current session without saving.
  Future<void> discard() async {
    await _stopHeartRate();
    await _subscription?.cancel();
    await _source?.stop();
    _ticker?.cancel();
    _snapshotTimer?.cancel();
    await _voice.stop();
    await _activities.clearActiveSession();
    _reset();
  }

  void _reset() {
    _workout = null;
    _workoutName = null;
    _follower = null;
    _route = null;
    _isRecording = false;
    _isPaused = false;
    _autoPaused = false;
    _awaitingSave = false;
    _autoPause = null;
    _cues = null;
    _isFinishing = false;
    _activityId = null;
    _startedAt = null;
    _pausedAt = null;
    _pausedTotal = Duration.zero;
    _stats = LiveStats.idle();
    notifyListeners();
  }

  /// Persists an in-progress session so it can be recovered after a crash.
  Future<void> persistActiveSession() async {
    if (!_isRecording || _track.points.isEmpty) return;
    final id = _activityId;
    if (id == null) return;

    final payload = jsonEncode({
      'id': id,
      'startedAt': _startedAt!.millisecondsSinceEpoch,
      'sport': _sport.id,
      'points': _track.points.map((p) => p.point.toJson()).toList(),
      'lapCount': _laps.length,
      'loopCount': _completedLoops.length,
    });

    // Stored in the settings table so recovery works before any activity row
    // exists.
    await _activities.saveActiveSession(id, payload);
  }

  bool _disposed = false;

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _subscription?.cancel();
    _ticker?.cancel();
    _snapshotTimer?.cancel();
    _events.close();
    super.dispose();
  }
}
