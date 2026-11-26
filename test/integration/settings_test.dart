import 'package:aawara_run/application/run_controller.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/repositories/settings_repository.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('radius round-trips', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final repo = SettingsRepository(db);

    final initial = await repo.load();
    expect(initial.loopRadiusMeters, 20);

    await repo.save(const RunSettings(loopRadiusMeters: 35));
    final reloaded = await repo.load();
    expect(reloaded.loopRadiusMeters, 35);

    await db.close();
  });
}
