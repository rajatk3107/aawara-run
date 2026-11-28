import 'dart:convert';

import '../../domain/models/training_plan.dart';
import '../database/app_database.dart';

/// The training plan, kept as JSON in user settings (so backups carry it).
class PlanRepository {
  PlanRepository(this._db);

  final AppDatabase _db;
  static const _key = 'training_plan';

  Future<TrainingPlan?> load() async {
    final row = await (_db.select(
      _db.userSettings,
    )..where((s) => s.key.equals(_key))).getSingleOrNull();
    if (row == null) return null;
    try {
      return TrainingPlan.fromJson(
        (jsonDecode(row.value) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> save(TrainingPlan plan) => _db
      .into(_db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(
          key: _key,
          value: jsonEncode(plan.toJson()),
        ),
      );

  Future<void> clear() =>
      (_db.delete(_db.userSettings)..where((s) => s.key.equals(_key))).go();
}
