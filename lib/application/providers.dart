import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../application/import_service.dart';
import '../application/merge_service.dart';
import '../application/records_service.dart';
import '../application/replay_video_exporter.dart';
import '../application/run_controller.dart';
import '../application/share_data_loader.dart';
import '../data/backup/backup_service.dart';
import '../data/backup/document_picker.dart';
import '../data/database/app_database.dart';
import '../data/device/health_sync.dart';
import '../data/device/heart_rate_sensor.dart';
import '../data/device/weekly_notifier.dart';
import '../data/device/incoming_files.dart';
import '../data/device/screen_awake.dart';
import '../data/location/device_location_source.dart';
import '../data/maps/static_map.dart';
import '../data/maps/tile_cache.dart';
import '../data/maps/tile_sources.dart';
import '../data/repositories/activity_repository.dart';
import '../data/repositories/gear_repository.dart';
import '../data/repositories/goal_repository.dart';
import '../data/repositories/photo_repository.dart';
import '../data/repositories/plan_repository.dart';
import '../data/repositories/pr_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/route_repository.dart';
import '../data/repositories/segment_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/weather_repository.dart';
import '../data/repositories/workout_repository.dart';
import '../data/routing/elevation_service.dart';
import '../data/routing/road_router.dart';
import '../data/weather/weather_client.dart';
import '../data/share/share_service.dart';
import '../data/share/video_encoder.dart';
import '../domain/engines/progress_engine.dart';
import '../domain/engines/splits_engine.dart';
import '../domain/engines/track_builder.dart';
import '../domain/engines/fitness.dart';
import '../domain/engines/grade_adjust.dart';
import '../domain/engines/heart_rate.dart';
import '../domain/engines/pace_zones.dart';
import '../domain/engines/trophy_engine.dart';
import '../domain/models/saved_route.dart';
import '../domain/models/weather.dart';
import '../domain/models/activity.dart';
import '../domain/models/activity_photo.dart';
import '../domain/models/activity_track.dart';
import '../domain/models/effort_entry.dart';
import '../domain/models/goal.dart';
import '../domain/models/cue_steps.dart';
import '../domain/models/gps_point.dart';
import '../domain/models/matched_activity.dart';
import '../domain/models/share_data.dart';
import '../domain/models/segment.dart';
import '../domain/models/sport.dart';
import '../domain/models/training_plan.dart';
import '../domain/models/workout.dart';

/// Single database instance for the app.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final activityRepositoryProvider = Provider<ActivityRepository>((ref) {
  return ActivityRepository(ref.watch(databaseProvider));
});

final prRepositoryProvider = Provider<PrRepository>((ref) {
  return PrRepository(ref.watch(databaseProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository(ref.watch(databaseProvider));
});

/// Whether the app checks and repairs records on start. Tests that don't
/// exercise it turn it off.
final startupRecordsCheckProvider = Provider<bool>((ref) => true);

final recordsServiceProvider = Provider<RecordsService>((ref) {
  return RecordsService(
    activities: ref.watch(activityRepositoryProvider),
    prs: ref.watch(prRepositoryProvider),
    photos: ref.watch(photoRepositoryProvider),
  );
});

/// Photos on activities, stored under the documents dir.
final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return PhotoRepository(
    ref.watch(databaseProvider),
    docsDir: getApplicationDocumentsDirectory,
  );
});

/// One activity's photos, in their order.
final activityPhotosProvider =
    StreamProvider.family<List<ActivityPhoto>, String>((ref, id) {
      return ref.watch(photoRepositoryProvider).watchFor(id);
    });

/// Every photo, newest activity first.
final allPhotosProvider = StreamProvider<List<PhotoWithActivity>>((ref) {
  return ref.watch(photoRepositoryProvider).watchAll();
});

final gearRepositoryProvider = Provider<GearRepository>((ref) {
  return GearRepository(ref.watch(databaseProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(ref.watch(databaseProvider));
});

/// Active shoes with their total distance.
final shoesProvider = StreamProvider<List<GearWithDistance>>((ref) {
  return ref.watch(gearRepositoryProvider).watchShoes(includeRetired: true);
});

/// Every recorded route, thinned for the Maps heatmap. Refreshes whenever
/// activities change.
final heatmapTracksProvider = FutureProvider<List<ActivityTrack>>((ref) {
  ref.watch(activitiesProvider);
  return ref.watch(activityRepositoryProvider).allTracks();
});

/// Runs on the same route as an activity (including itself), oldest first.
final matchedActivitiesProvider =
    FutureProvider.family<List<MatchedActivity>, String>((ref, id) {
      ref.watch(activitiesProvider);
      return ref.watch(activityRepositoryProvider).matchedActivities(id);
    });

/// Every stored effort at a distance, fastest first.
final effortsAtDistanceProvider =
    FutureProvider.family<List<EffortEntry>, double>((ref, meters) {
      ref.watch(activitiesProvider);
      return ref.watch(activityRepositoryProvider).effortsAtDistance(meters);
    });

/// The local profile. Invalidate after saving.
final shareServiceProvider = Provider<ShareService>((ref) => ShareService());

/// Picks a photo from the gallery; null when the user cancels.
final photoPickerProvider = Provider<Future<String?> Function()>((ref) {
  return () async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2160,
    );
    return file?.path;
  };
});

enum PhotoSource { camera, gallery }

/// Takes or picks photos for an activity; empty when the user cancels.
/// Images are resized to 2160 px on the long side.
final photoSourceProvider =
    Provider<Future<List<String>> Function(PhotoSource source)>((ref) {
      return (source) async {
        final picker = ImagePicker();
        if (source == PhotoSource.camera) {
          final file = await picker.pickImage(
            source: ImageSource.camera,
            maxWidth: 2160,
            maxHeight: 2160,
            imageQuality: 88,
          );
          return file == null ? const [] : [file.path];
        }
        final files = await picker.pickMultiImage(
          maxWidth: 2160,
          maxHeight: 2160,
          imageQuality: 88,
        );
        return [for (final f in files) f.path];
      };
    });

/// What the share cards show for one activity.
final shareDataProvider = FutureProvider.family<ShareData?, String>((
  ref,
  id,
) async {
  final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
  return loadShareData(
    ref.watch(activityRepositoryProvider),
    ref.watch(profileRepositoryProvider),
    id,
    useMiles: useMiles,
    weather: ref.watch(weatherRepositoryProvider),
  );
});

/// The current time. Overridden in tests so week boundaries are fixed.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(ref.watch(databaseProvider));
});

/// Every saved activity reduced to what progress analysis needs.
final factsProvider = FutureProvider<List<ActivityFacts>>((ref) async {
  final rows = await ref.watch(activitiesProvider.future);
  return [
    for (final r in rows)
      ActivityFacts(
        id: r.id,
        startedAt: r.startedAt,
        distanceMeters: r.distanceMeters,
        moving: Duration(milliseconds: r.movingMs),
        elevationGain: r.elevationGain,
        sport: SportType.fromId(r.sportType),
      ),
  ];
});

final goalsProvider = AsyncNotifierProvider<GoalsNotifier, List<Goal>>(
  GoalsNotifier.new,
);

class GoalsNotifier extends AsyncNotifier<List<Goal>> {
  @override
  Future<List<Goal>> build() => ref.watch(goalRepositoryProvider).load();

  Future<void> add(Goal goal) async => _write([...await future, goal]);

  Future<void> removeAt(int index) async {
    final next = [...await future]..removeAt(index);
    await _write(next);
  }

  Future<void> _write(List<Goal> next) async {
    state = AsyncData(next);
    await ref.read(goalRepositoryProvider).save(next);
  }
}

final profileProvider = FutureProvider<Profile>((ref) {
  return ref.watch(profileRepositoryProvider).load();
});

/// Persistent tile cache, opened once at startup.
///
/// Null when the platform cannot provide a writable directory, in which case
/// maps fall back to uncached network tiles.
final tileCacheProvider = FutureProvider<TileCache?>((ref) async {
  return TileCache.open();
});

/// Cached tile statistics, refreshed after downloads and clears.
final tileCacheStatsProvider = FutureProvider<TileCacheStats>((ref) async {
  final cache = await ref.watch(tileCacheProvider.future);
  if (cache == null) {
    return const TileCacheStats(bytes: 0, count: 0, persistent: false);
  }
  return TileCacheStats(
    bytes: await cache.sizeBytes(),
    count: await cache.entryCount(),
    persistent: cache.isPersistent,
  );
});

class TileCacheStats {
  const TileCacheStats({
    required this.bytes,
    required this.count,
    required this.persistent,
  });

  final int bytes;
  final int count;
  final bool persistent;

  String get sizeLabel {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}

/// User settings, loaded once and mutated through the notifier.
final settingsProvider = AsyncNotifierProvider<SettingsNotifier, RunSettings>(
  SettingsNotifier.new,
);

class SettingsNotifier extends AsyncNotifier<RunSettings> {
  @override
  Future<RunSettings> build() async {
    return ref.watch(settingsRepositoryProvider).load();
  }

  Future<void> mutate(RunSettings Function(RunSettings) transform) async {
    final current = state.valueOrNull ?? const RunSettings();
    final next = transform(current);
    state = AsyncData(next);
    await ref.read(settingsRepositoryProvider).save(next);
  }

  /// Switching units keeps the cue step: 2 km becomes 2 mi.
  Future<void> setUseMiles(bool value) => mutate(
    (s) => s.useMiles == value
        ? s
        : s.copyWith(
            useMiles: value,
            audioCueIntervalMeters: convertCue(
              s.audioCueIntervalMeters,
              toMiles: value,
            ),
          ),
  );

  Future<void> setAutoLoop(bool value) =>
      mutate((s) => s.copyWith(autoLoopDetection: value));

  Future<void> setLoopRadius(double value) =>
      mutate((s) => s.copyWith(loopRadiusMeters: value));

  Future<void> setVoice(bool value) =>
      mutate((s) => s.copyWith(voiceAnnouncements: value));

  Future<void> setMilestoneNotifications(bool value) =>
      mutate((s) => s.copyWith(milestoneNotifications: value));

  Future<void> setMapStyle(MapStyle value) =>
      mutate((s) => s.copyWith(mapStyle: value));

  Future<void> setUseOnlineMaps(bool value) =>
      mutate((s) => s.copyWith(useOnlineMaps: value));
}

/// Builds the location source used when a run starts.
///
/// Overridable so tests can script permission outcomes without a platform
/// channel.
final locationSourceFactoryProvider = Provider<DeviceLocationSource Function()>(
  (ref) => DeviceLocationSource.new,
);

/// The active run controller.
final runControllerProvider = ChangeNotifierProvider<RunController>((ref) {
  final controller = RunController(
    activities: ref.watch(activityRepositoryProvider),
    prs: ref.watch(prRepositoryProvider),
    segments: ref.watch(segmentRepositoryProvider),
    heartRate: ref.watch(heartRateSensorProvider),
    settings: ref.read(settingsProvider).valueOrNull ?? const RunSettings(),
  );

  // Settings load asynchronously and can change at any time. Push them into
  // the existing controller rather than watching the provider: watching would
  // rebuild this provider when settings resolve, disposing a controller that
  // may be mid-run and leaving listeners holding a dead instance.
  ref.listen(settingsProvider, (_, next) {
    final value = next.valueOrNull;
    if (value != null) controller.updateSettings(value);
  });

  // ChangeNotifierProvider disposes the notifier itself; adding an explicit
  // ref.onDispose(controller.dispose) would dispose it twice.
  return controller;
});

/// Live stats from the active run.
final liveStatsProvider = Provider<LiveStats>((ref) {
  final controller = ref.watch(runControllerProvider);
  return controller.stats;
});

/// All activities, newest first.
final activitiesProvider = StreamProvider<List<ActivityRow>>((ref) {
  return ref.watch(activityRepositoryProvider).watchActivities();
});

/// Current personal records.
final personalRecordsProvider = StreamProvider<List<PersonalRecord>>((ref) {
  return ref.watch(prRepositoryProvider).watchAll();
});

/// Weekly volume for the home dashboard.
final weeklyVolumeProvider = FutureProvider<List<(DateTime, double)>>((ref) {
  ref.watch(activitiesProvider);
  return ref.watch(activityRepositoryProvider).weeklyVolume();
});

/// Total lifetime distance.
final totalDistanceProvider = FutureProvider<double>((ref) {
  ref.watch(activitiesProvider);
  return ref.watch(activityRepositoryProvider).totalDistance();
});

/// A single activity row.
final activityProvider = FutureProvider.family<ActivityRow?, String>((ref, id) {
  return ref.watch(activityRepositoryProvider).activityById(id);
});

/// The GPS track for an activity, rebuilt into annotated track points.
final activityTrackProvider = FutureProvider.family<List<TrackPoint>, String>((
  ref,
  id,
) async {
  final repo = ref.watch(activityRepositoryProvider);
  final raw = await repo.pointsFor(id);
  if (raw.isEmpty) return const [];
  final builder = TrackBuilder();
  builder.start(raw.first.timestamp);
  for (final p in raw) {
    builder.add(p);
  }
  return builder.points;
});

/// Splits for an activity in a given unit.
final activitySplitsProvider =
    FutureProvider.family<List<RunSplit>, (String, String)>((ref, args) {
      return ref
          .watch(activityRepositoryProvider)
          .splitsFor(args.$1, unit: args.$2);
    });

/// Loops for an activity.
final activityLoopsProvider = FutureProvider.family<List<Loop>, String>((
  ref,
  id,
) {
  return ref.watch(activityRepositoryProvider).loopsFor(id);
});

/// Laps for an activity.
final activityLapsProvider = FutureProvider.family<List<Lap>, String>((
  ref,
  id,
) {
  return ref.watch(activityRepositoryProvider).lapsFor(id);
});

/// Milestones for an activity.
final activityMilestonesProvider =
    FutureProvider.family<List<Milestone>, String>((ref, id) {
      return ref.watch(activityRepositoryProvider).milestonesFor(id);
    });

/// An unfinished session recovered from a previous app run, if any.
final recoverableSessionProvider = FutureProvider<RecoveredSession?>((
  ref,
) async {
  final repo = ref.watch(activityRepositoryProvider);
  final payload = await repo.loadActiveSession();
  if (payload == null) return null;

  final points = (payload['points'] as List)
      .map((e) => GpsPoint.fromJson(e as Map<String, dynamic>))
      .toList();
  if (points.length < 2) return null;

  return RecoveredSession(
    id: payload['id'] as String,
    startedAt: DateTime.fromMillisecondsSinceEpoch(payload['startedAt'] as int),
    points: points,
  );
});

/// A session that was interrupted before it could be saved.
class RecoveredSession {
  const RecoveredSession({
    required this.id,
    required this.startedAt,
    required this.points,
  });

  final String id;
  final DateTime startedAt;
  final List<GpsPoint> points;

  double get distanceMeters {
    final builder = TrackBuilder();
    builder.start(points.first.timestamp);
    for (final p in points) {
      builder.add(p);
    }
    return builder.distanceMeters;
  }
}

/// Best efforts recorded for an activity.
final activityBestEffortsProvider =
    FutureProvider.family<List<BestEffort>, String>((ref, id) {
      return ref.watch(activityRepositoryProvider).bestEffortsFor(id);
    });

/// Pace series for an activity's chart.
final activityPaceSeriesProvider =
    FutureProvider.family<List<(double, double)>, String>((ref, id) async {
      final track = await ref.watch(activityTrackProvider(id).future);
      if (track.length < 2) return const [];
      final builder = TrackBuilder();
      builder.start(track.first.timestamp);
      for (final p in track) {
        builder.add(p.point);
      }
      return builder.paceSeries(stepMeters: 50);
    });

/// Elevation series for an activity's chart.
final activityElevationSeriesProvider =
    FutureProvider.family<List<(double, double)>, String>((ref, id) async {
      final track = await ref.watch(activityTrackProvider(id).future);
      if (track.length < 2) return const [];
      final builder = TrackBuilder();
      builder.start(track.first.timestamp);
      for (final p in track) {
        builder.add(p.point);
      }
      return builder.elevationSeries(maxPoints: 160);
    });

/// Track-derived stats for activities saved before schema v2.
///
/// Those rows have 0 in the newer columns (max elevation, peak speed, fastest
/// split). Rather than show a misleading zero, recompute them from the stored
/// GPS points when the column is empty.
final activityDerivedStatsProvider =
    FutureProvider.family<ActivityDerivedStats, String>((ref, id) async {
      final track = await ref.watch(activityTrackProvider(id).future);
      if (track.length < 2) return ActivityDerivedStats.empty();

      final builder = TrackBuilder();
      builder.start(track.first.timestamp);
      for (final p in track) {
        builder.add(p.point);
      }

      final kmSplits = const SplitsEngine().compute(
        builder,
        unitMeters: 1000,
        unitLabel: 'km',
      );
      // Include partial splits: a short run still has a meaningful fastest pace,
      // and showing "--:--" for a real effort is misleading.
      final usable = kmSplits.where((s) => s.distanceMeters > 100).toList();
      final fastest = usable.isEmpty
          ? 0.0
          : usable
                .map((s) => s.paceSecondsPerKm)
                .reduce((a, b) => a < b ? a : b);

      return ActivityDerivedStats(
        maxElevation: builder.maxElevation,
        minElevation: builder.minElevation,
        maxSpeedKmh: builder.maxSpeedKmh,
        fastestSplitSecondsPerKm: fastest,
      );
    });

class ActivityDerivedStats {
  const ActivityDerivedStats({
    required this.maxElevation,
    required this.minElevation,
    required this.maxSpeedKmh,
    required this.fastestSplitSecondsPerKm,
  });

  final double maxElevation;
  final double minElevation;
  final double maxSpeedKmh;
  final double fastestSplitSecondsPerKm;

  static ActivityDerivedStats empty() => const ActivityDerivedStats(
    maxElevation: 0,
    minElevation: 0,
    maxSpeedKmh: 0,
    fastestSplitSecondsPerKm: 0,
  );
}

/// Writes and restores the one-file backup.
final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    db: ref.watch(databaseProvider),
    docsDir: getApplicationDocumentsDirectory,
    tempDir: getTemporaryDirectory,
  ),
);

/// Android's Save-as / Open pickers. Overridden in tests.
final documentPickerProvider = Provider<DocumentPicker>(
  (ref) => const DocumentPicker(),
);

/// When the last backup was saved; null when never.
final lastBackupProvider = FutureProvider<DateTime?>(
  (ref) => ref.watch(backupServiceProvider).lastBackupAt(),
);

/// Makes every screen re-read the database, e.g. after a restore swapped
/// all of its rows. Everything that reads data goes through a repository.
void reloadAllData(WidgetRef ref) {
  for (final p in <ProviderOrFamily>[
    activityRepositoryProvider,
    prRepositoryProvider,
    settingsRepositoryProvider,
    gearRepositoryProvider,
    profileRepositoryProvider,
    goalRepositoryProvider,
    photoRepositoryProvider,
    workoutRepositoryProvider,
    planRepositoryProvider,
    segmentRepositoryProvider,
    lastBackupProvider,
  ]) {
    ref.invalidate(p);
  }
}

/// Keeps the screen on while recording. Overridden in tests.
final screenAwakeProvider = Provider<ScreenAwake>((ref) => const ScreenAwake());

/// Trophies and monthly badges, recomputed from every activity.
final trophyCaseProvider = FutureProvider<TrophyCase>((ref) async {
  final facts = await ref.watch(factsProvider.future);
  return TrophyEngine.evaluate(facts, now: ref.watch(clockProvider)());
});

/// The basemap every route map uses, and whether to draw offline instead
/// ("Use online maps" off). Follows Settings › Map.
final mapAppearanceProvider = Provider<(TileSource, bool)>((ref) {
  final s = ref.watch(settingsProvider).valueOrNull;
  return (
    TileSource.forStyle(s?.mapStyle ?? MapStyle.dark),
    !(s?.useOnlineMaps ?? true),
  );
});

/// Fetches one map tile: through the tile cache when there is one.
final tileFetcherProvider = Provider<TileFetch>((ref) {
  return (url) async {
    final cache = await ref.read(tileCacheProvider.future);
    if (cache != null) return cache.fetchBytes(url);
    try {
      final r = await http.get(
        Uri.parse(url),
        headers: const {'User-Agent': 'AawaraRun/1.0 (running app)'},
      );
      return r.statusCode == 200 && r.bodyBytes.isNotEmpty ? r.bodyBytes : null;
    } catch (_) {
      return null;
    }
  };
});

final staticMapRendererProvider = Provider<StaticMapRenderer>(
  (ref) => StaticMapRenderer(ref.watch(tileFetcherProvider)),
);

/// A real map behind a share card's route; null offline or without a route.
/// Each map is a full-size image (about 8 MB), so it is dropped, and its
/// pixels freed, as soon as no card shows it.
final staticMapProvider = FutureProvider.autoDispose
    .family<StaticMap?, StaticMapKey>((ref, key) async {
      final data = await ref.watch(shareDataProvider(key.activityId).future);
      if (data == null || data.route.length < 2) return null;
      StaticMap? map;
      try {
        map = await ref
            .watch(staticMapRendererProvider)
            .render(
              data.route,
              size: key.size,
              source: TileSource.byId(key.sourceId),
              padding: key.padding,
            );
      } catch (_) {
        return null;
      }
      ref.onDispose(() => map?.image.dispose());
      return map;
    });

/// A real map for an activity card in the feed, from the activity's own
/// track; null without a route or when the tiles can't be had. Freed as
/// soon as the card scrolls away.
final feedMapProvider = FutureProvider.autoDispose
    .family<StaticMap?, StaticMapKey>((ref, key) async {
      final track = await ref.watch(
        activityTrackProvider(key.activityId).future,
      );
      if (track.length < 2) return null;
      StaticMap? map;
      try {
        map = await ref
            .watch(staticMapRendererProvider)
            .render(
              [for (final p in track) (p.lat, p.lon)],
              size: key.size,
              source: TileSource.byId(key.sourceId),
              padding: key.padding,
              allowGaps: true,
              tileScale: 2,
            );
      } catch (_) {
        return null;
      }
      ref.onDispose(() => map?.image.dispose());
      return map;
    });

/// Encodes the replay video. Overridden in tests.
final videoEncoderProvider = Provider<VideoEncoder>(
  (ref) => const AndroidVideoEncoder(),
);

final replayExporterProvider = Provider<ReplayVideoExporter>(
  (ref) => ReplayVideoExporter(
    encoder: ref.watch(videoEncoderProvider),
    tempDir: getTemporaryDirectory,
  ),
);

/// Imports Strava exports and single GPX/FIT/TCX files.
final importServiceProvider = Provider<ImportService>(
  (ref) => ImportService(
    activities: ref.watch(activityRepositoryProvider),
    photos: ref.watch(photoRepositoryProvider),
    tempDir: getTemporaryDirectory,
  ),
);

/// Files opened with or shared to the app. Overridden in tests.
final incomingFilesProvider = Provider<IncomingFiles>((ref) => IncomingFiles());

Future<FitnessEstimate?> _fitnessNow(Ref ref) async {
  final now = ref.watch(clockProvider)();
  final efforts = await ref
      .watch(activityRepositoryProvider)
      .effortsSince(now.subtract(Fitness.window));
  return Fitness.estimate(efforts, now: now);
}

/// Ticks whenever best efforts are written or cleared (imports and the
/// records rebuild change them without always changing a PR).
final bestEffortsChangesProvider = StreamProvider<int>((ref) {
  final db = ref.watch(databaseProvider);
  var n = 0;
  return db
      .tableUpdates(TableUpdateQuery.onTable(db.bestEfforts))
      .map((_) => ++n);
});

/// Fitness from your best efforts of the last 12 weeks; null without one
/// of 3 km or more. Refreshes when records or best efforts change.
final fitnessProvider = FutureProvider<FitnessEstimate?>((ref) {
  ref.watch(personalRecordsProvider);
  ref.watch(bestEffortsChangesProvider);
  return _fitnessNow(ref);
});

/// The same, read once (no live database stream), for Settings.
final fitnessSnapshotProvider = FutureProvider.autoDispose<FitnessEstimate?>(
  _fitnessNow,
);

/// Monthly fitness over the last year, for the trend line.
final fitnessHistoryProvider = FutureProvider<List<(DateTime, double)>>((
  ref,
) async {
  ref.watch(personalRecordsProvider);
  ref.watch(bestEffortsChangesProvider);
  final now = ref.watch(clockProvider)();
  final efforts = await ref
      .watch(activityRepositoryProvider)
      .effortsSince(DateTime(now.year - 1, now.month - 3));
  return Fitness.history(efforts, now: now);
});

/// Threshold pace in seconds per km: yours if set in Settings, otherwise
/// from your fitness; null when neither is known.
final thresholdPaceProvider = FutureProvider<double?>((ref) async {
  final override = (await ref.watch(
    settingsProvider.future,
  )).thresholdPaceOverride;
  if (override != null) return override;
  return (await ref.watch(fitnessProvider.future))?.paces.threshold;
});

/// Grade-adjusted pace for one activity; null without altitude data.
final activityGapProvider = FutureProvider.family<double?, String>((
  ref,
  id,
) async {
  final track = await ref.watch(activityTrackProvider(id).future);
  return GradeAdjust.gapSecondsPerKm(track);
});

/// Time in each pace zone for one activity; null without a threshold.
final activityZonesProvider = FutureProvider.family<List<Duration>?, String>((
  ref,
  id,
) async {
  final threshold = await ref.watch(thresholdPaceProvider.future);
  if (threshold == null) return null;
  final track = await ref.watch(activityTrackProvider(id).future);
  if (track.length < 2) return null;
  return PaceZones.timeIn(track, threshold);
});

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => WorkoutRepository(ref.watch(databaseProvider)),
);

/// Workouts you've built (the templates are in [Workout.templates]).
final savedWorkoutsProvider = FutureProvider<List<Workout>>(
  (ref) => ref.watch(workoutRepositoryProvider).load(),
);

final planRepositoryProvider = Provider<PlanRepository>(
  (ref) => PlanRepository(ref.watch(databaseProvider)),
);

/// The training plan, if one is set up. Invalidate after changing it.
final planProvider = FutureProvider<TrainingPlan?>(
  (ref) => ref.watch(planRepositoryProvider).load(),
);

final segmentRepositoryProvider = Provider<SegmentRepository>(
  (ref) => SegmentRepository(
    ref.watch(databaseProvider),
    ref.watch(activityRepositoryProvider),
  ),
);

/// Every segment with its best time and effort count. Invalidate after
/// creating, deleting or re-matching.
final segmentsProvider = FutureProvider<List<(Segment, Duration?, int)>>(
  (ref) => ref.watch(segmentRepositoryProvider).summaries(),
);

/// One activity's segment times, ranked.
final activitySegmentsProvider =
    FutureProvider.family<List<SegmentEffort>, String>(
      (ref, id) => ref.watch(segmentRepositoryProvider).effortsFor(id),
    );

/// Every time on one segment, fastest first.
final segmentEffortsProvider =
    FutureProvider.family<List<SegmentEffort>, String>(
      (ref, id) => ref.watch(segmentRepositoryProvider).efforts(id),
    );

/// (max, resting) heart rate: yours if set, else the highest seen (when
/// above 150) or 190, and 60 at rest.
final heartProfileProvider = FutureProvider<(int, int)>((ref) async {
  final s = await ref.watch(settingsProvider.future);
  final seen = await ref.watch(activityRepositoryProvider).highestHeartRate();
  final max = s.maxHeartRate ?? (seen != null && seen > 150 ? seen : 190);
  return (max, s.restingHeartRate ?? 60);
});

/// Heart rate for one activity, or null when it has none.
class ActivityHeart {
  const ActivityHeart({
    required this.avg,
    required this.max,
    required this.zones,
    required this.effort,
    required this.series,
    required this.zoneMax,
  });

  final int avg;
  final int max;
  final List<Duration> zones;

  /// Banister TRIMP.
  final double effort;

  /// (metres, bpm) about every 50 m, for the chart.
  final List<(double, double)> series;

  /// The max heart rate the zones were worked out from.
  final int zoneMax;
}

final activityHeartProvider = FutureProvider.family<ActivityHeart?, String>((
  ref,
  id,
) async {
  final hr = await ref.watch(activityRepositoryProvider).heartRatesFor(id);
  final stats = HeartStats.of(hr);
  if (stats == null) return null;
  final track = await ref.watch(activityTrackProvider(id).future);
  final (max, rest) = await ref.watch(heartProfileProvider.future);
  final series = <(double, double)>[];
  var bucket = 0.0, sum = 0, n = 0;
  for (var i = 0; i < track.length && i < hr.length; i++) {
    final b = hr[i];
    if (b != null) {
      sum += b;
      n++;
    }
    if (track[i].cumulativeMeters - bucket >= 50 || i == track.length - 1) {
      if (n > 0) series.add((track[i].cumulativeMeters, sum / n));
      bucket = track[i].cumulativeMeters;
      sum = 0;
      n = 0;
    }
  }
  return ActivityHeart(
    avg: stats.$1,
    max: stats.$2,
    zones: HeartZones.timeIn(track, hr, max),
    effort: trimp(track, hr, max: max, rest: rest),
    series: series,
    zoneMax: max,
  );
});

/// The Bluetooth heart-rate sensor link. Overridden in tests.
final heartRateSensorProvider = Provider<HeartRateSensor>(
  (ref) => AndroidHeartRateSensor(),
);

/// Health Connect (write runs, read watch heart rate). Overridden in tests.
final healthSyncProvider = Provider<HealthSync>((ref) => HealthConnectSync());

/// Shared HTTP client for online helpers (routing, elevation).
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Snaps drawn routes to footpaths and roads. Overridden in tests.
final roadRouterProvider = Provider<RoadRouter>(
  (ref) => OsrmRouter(ref.watch(httpClientProvider)),
);

/// Ground height along routes. Overridden in tests.
final elevationServiceProvider = Provider<ElevationService>(
  (ref) => OpenMeteoElevation(ref.watch(httpClientProvider)),
);

final routeRepositoryProvider = Provider<RouteRepository>(
  (ref) => RouteRepository(ref.watch(databaseProvider)),
);

/// Saved routes, newest first. Invalidate after changing them.
final routesProvider = FutureProvider<List<SavedRoute>>(
  (ref) => ref.watch(routeRepositoryProvider).all(),
);

/// A route picked on its page with "Run this route"; the Record screen
/// takes it as the route to follow.
final pendingRouteProvider = StateProvider<SavedRoute?>((ref) => null);

/// Weather lookups. Overridden in tests.
final weatherClientProvider = Provider<WeatherClient>(
  (ref) => OpenMeteoWeather(ref.watch(httpClientProvider)),
);

final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => WeatherRepository(
    ref.watch(databaseProvider),
    ref.watch(weatherClientProvider),
  ),
);

/// The stored weather at an activity's start; null when unknown. Never
/// fetches (saving and the start-up sweep do that).
final activityWeatherProvider = FutureProvider.autoDispose
    .family<Weather?, String>(
      (ref, id) => ref.watch(weatherRepositoryProvider).get(id),
    );

/// Start-up background work (weather sweep, weekly summary). Off in tests
/// that don't want it.
final startupSweepsProvider = Provider<bool>((ref) => true);

/// The Monday-morning summary notification. Overridden in tests.
final weeklyNotifierProvider = Provider<WeeklyNotifier>(
  (ref) => LocalWeeklyNotifier(),
);

final mergeServiceProvider = Provider<MergeService>(
  (ref) => MergeService(
    activities: ref.watch(activityRepositoryProvider),
    photos: ref.watch(photoRepositoryProvider),
    records: ref.watch(recordsServiceProvider),
    segments: ref.watch(segmentRepositoryProvider),
  ),
);
