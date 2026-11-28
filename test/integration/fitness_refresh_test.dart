import 'dart:io';

import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/domain/models/activity.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/sim_route.dart';

void main() {
  test(
    'the predictor refreshes when best efforts change without a new PR',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final root = Directory.systemTemp.createTempSync('fit');
      final now = DateTime(2026, 11, 28, 12);
      final container = ProviderContainer(
        overrides: [
          databaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(() => now),
        ],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
        root.deleteSync(recursive: true);
      });

      final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
      String gpx(DateTime start, double pace) {
        final pts = sim.straight(
          meters: 5100,
          paceSecondsPerKm: pace,
          startAt: start,
          sampleSeconds: 2,
        );
        return '<gpx><trk><trkseg>${pts.map((q) => '<trkpt lat="${q.lat}" lon="${q.lon}"><time>${q.timestamp.toUtc().toIso8601String()}</time></trkpt>').join()}</trkseg></trk></gpx>';
      }

      final service = ImportService(
        activities: ActivityRepository(db),
        photos: PhotoRepository(db, docsDir: () async => root),
        tempDir: () async => root,
      );
      // An old fast 5K (it holds the PRs) and a recent slower one.
      for (final (name, start, pace) in [
        ('old.gpx', DateTime(2019, 6, 8, 6), 300.0),
        ('new.gpx', now.subtract(const Duration(days: 10)), 400.0),
      ]) {
        final f = File(p.join(root.path, name))
          ..writeAsStringSync(gpx(start, pace));
        await service.importFile(f.path);
      }

      // Imports save no best efforts; the records rebuild does that later.
      container.listen(fitnessProvider, (_, _) {}, fireImmediately: true);
      expect(await container.read(fitnessProvider.future), isNull);

      // The recent run gets its best efforts (as a rebuild writes them) but
      // sets no PR, so the PR table doesn't change.
      final activities = ActivityRepository(db);
      final recent = (await activities.allActivities()).firstWhere(
        (a) => a.startedAt.year == 2026,
      );
      await activities.replaceBestEfforts(recent.id, const [
        BestEffort(distanceMeters: 5000, label: '5K', seconds: 2000, rank: 1),
      ]);
      for (var i = 0; i < 20; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      final fitness = await container.read(fitnessProvider.future);
      expect(fitness, isNotNull);
      expect(fitness!.fromTime, const Duration(seconds: 2000));
    },
  );
}
