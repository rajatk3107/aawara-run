import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/weather_repository.dart';
import 'package:aawara_run/data/weather/weather_client.dart';
import 'package:aawara_run/domain/models/weather.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _Client implements WeatherClient {
  bool offline = false;
  final asked = <(double, double, DateTime)>[];
  @override
  Future<Weather?> at(double lat, double lon, DateTime start) async {
    asked.add((lat, lon, start));
    if (offline) return null;
    return const Weather(
      temperature: 24,
      feelsLike: 26,
      humidity: 60,
      windKmh: 12,
      code: 0,
    );
  }
}

void main() {
  late AppDatabase db;
  late _Client client;
  late WeatherRepository repo;
  final now = DateTime(2026, 11, 28, 12);

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    client = _Client();
    repo = WeatherRepository(db, client, now: () => now);
  });
  tearDown(() => db.close());

  Future<void> activity(String id, DateTime start, {bool track = true}) async {
    await db
        .into(db.activities)
        .insert(
          ActivitiesCompanion.insert(
            id: id,
            name: const Value('Run'),
            startedAt: start,
          ),
        );
    if (!track) return;
    for (var i = 0; i < 3; i++) {
      await db
          .into(db.gpsPoints)
          .insert(
            GpsPointsCompanion.insert(
              activityId: id,
              sequence: i,
              lat: 12.97 + i / 1000,
              lon: 77.59,
              timestamp: start.add(Duration(seconds: i)),
            ),
          );
    }
  }

  test('fill asks for the start point and time, and keeps it', () async {
    final start = DateTime(2026, 11, 27, 6, 30);
    await activity('a', start);
    final w = await repo.fill('a');
    expect(w!.temperature, 24);
    expect(client.asked.single, (12.97, 77.59, start));
    expect((await repo.get('a'))!.code, 0);
    // Already known: no second request.
    await repo.fill('a');
    expect(client.asked, hasLength(1));
  });

  test('no track, no request', () async {
    await activity('m', DateTime(2026, 11, 27), track: false);
    expect(await repo.fill('m'), isNull);
    expect(client.asked, isEmpty);
  });

  test('offline stores nothing, and a later sweep fills it', () async {
    await activity('a', DateTime(2026, 11, 27));
    client.offline = true;
    expect(await repo.fill('a'), isNull);
    expect(await repo.get('a'), isNull);
    client.offline = false;
    expect(await repo.sweep(), 1);
    expect(await repo.get('a'), isNotNull);
  });

  test(
    'the sweep is newest first, limited, and skips old or tracked-less',
    () async {
      for (var d = 1; d <= 5; d++) {
        await activity('d$d', now.subtract(Duration(days: d)));
      }
      await activity('old', now.subtract(const Duration(days: 40)));
      await activity(
        'manual',
        now.subtract(const Duration(hours: 2)),
        track: false,
      );
      expect(await repo.sweep(limit: 3), 3);
      expect([for (final a in client.asked) a.$3.day], [27, 26, 25]);
      expect(await repo.sweep(limit: 10), 2);
      expect(await repo.get('old'), isNull);
    },
  );

  test('deleting the activity removes its weather', () async {
    await activity('a', DateTime(2026, 11, 27));
    await repo.fill('a');
    await (db.delete(db.activities)..where((t) => t.id.equals('a'))).go();
    expect(await db.select(db.activityWeather).get(), isEmpty);
  });
}
