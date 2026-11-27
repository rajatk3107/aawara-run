import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/core/utils/formatters.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = SettingsRepository(db);
  });
  tearDown(() => db.close());

  test(
    'new settings default to run off, ride on, 1 km cues, status on',
    () async {
      final s = await repo.load();
      expect(s.autoPauseRun, isFalse);
      expect(s.autoPauseRide, isTrue);
      expect(s.audioCueIntervalMeters, 1000);
      expect(s.announceStatus, isTrue);
      const fresh = RunSettings();
      expect(fresh.autoPauseRun, isFalse);
      expect(fresh.audioCueIntervalMeters, 1000);
    },
  );

  test('new settings round-trip through SettingsRepository', () async {
    final loaded = await repo.load();
    await repo.save(
      loaded.copyWith(
        autoPauseRun: true,
        autoPauseRide: false,
        audioCueIntervalMeters: 500,
        announceStatus: false,
      ),
    );
    final s = await repo.load();
    expect(s.autoPauseRun, isTrue);
    expect(s.autoPauseRide, isFalse);
    expect(s.audioCueIntervalMeters, 500);
    expect(s.announceStatus, isFalse);
  });

  test('keep screen on defaults to on and round-trips', () async {
    expect((await repo.load()).keepScreenOn, isTrue);
    await repo.save((await repo.load()).copyWith(keepScreenOn: false));
    expect((await repo.load()).keepScreenOn, isFalse);
  });

  test('audio cues can be switched off with interval 0', () async {
    await repo.save((await repo.load()).copyWith(audioCueIntervalMeters: 0));
    expect((await repo.load()).audioCueIntervalMeters, 0);
  });

  test('calories scale with weight', () {
    const t = Duration(minutes: 30);
    expect(
      Fmt.calories(5000, t, weightKg: 100),
      greaterThan(Fmt.calories(5000, t, weightKg: 50)),
    );
    expect(Fmt.calories(5000, t), Fmt.calories(5000, t, weightKg: 70));
  });
}
