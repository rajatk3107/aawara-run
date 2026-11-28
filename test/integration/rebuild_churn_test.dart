import 'dart:io';

import 'package:aawara_run/application/import_service.dart';
import 'package:aawara_run/application/records_service.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/activity_repository.dart';
import 'package:aawara_run/data/repositories/photo_repository.dart';
import 'package:aawara_run/data/repositories/pr_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/sim_route.dart';

void main() {
  test(
    'a records rebuild updates the activity list once, not per activity',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      final root = Directory.systemTemp.createTempSync('churn');
      addTearDown(() async {
        await db.close();
        root.deleteSync(recursive: true);
      });
      final acts = ActivityRepository(db);
      final svc = ImportService(
        activities: acts,
        photos: PhotoRepository(db, docsDir: () async => root),
        tempDir: () async => root,
      );
      final sim = SimRoute(startLat: 12.97, startLon: 77.59);
      for (var d = 0; d < 8; d++) {
        final pts = sim.straight(
          meters: 3000,
          startAt: DateTime(2026, 11, 1 + d, 7),
          sampleSeconds: 3,
        );
        final gpx =
            '<gpx><trk><trkseg>${pts.map((q) => '<trkpt lat="${q.lat}" lon="${q.lon}"><time>${q.timestamp.toUtc().toIso8601String()}</time></trkpt>').join()}</trkseg></trk></gpx>';
        final f = File(p.join(root.path, 'r$d.gpx'))..writeAsStringSync(gpx);
        await svc.importFile(f.path);
      }

      var updates = 0;
      final sub = acts.watchActivities().listen((_) => updates++);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      final before = updates;
      await RecordsService(
        activities: acts,
        prs: PrRepository(db),
      ).rebuildAll();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await sub.cancel();
      expect(updates - before, lessThanOrEqualTo(1));
    },
  );
}
