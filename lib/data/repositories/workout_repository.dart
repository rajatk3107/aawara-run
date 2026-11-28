import 'dart:convert';

import 'package:uuid/uuid.dart';

import '../../domain/models/workout.dart';
import '../database/app_database.dart';

/// Workouts you've built, kept as JSON in user settings (so backups carry
/// them).
class WorkoutRepository {
  WorkoutRepository(this._db);

  final AppDatabase _db;
  static const _key = 'workouts';

  Future<List<Workout>> load() async {
    final row = await (_db.select(
      _db.userSettings,
    )..where((s) => s.key.equals(_key))).getSingleOrNull();
    if (row == null) return const [];
    try {
      return [
        for (final w in jsonDecode(row.value) as List)
          Workout.fromJson((w as Map).cast<String, Object?>()),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<void> save(List<Workout> workouts) => _db
      .into(_db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(
          key: _key,
          value: jsonEncode([for (final w in workouts) w.toJson()]),
        ),
      );

  /// Saves [w] with a fresh id and returns it.
  Future<Workout> add(Workout w) async {
    final saved = Workout(
      id: 'custom-${const Uuid().v4()}',
      name: w.name,
      warmup: w.warmup,
      reps: w.reps,
      repeat: w.repeat,
      cooldown: w.cooldown,
    );
    await save([...await load(), saved]);
    return saved;
  }

  Future<void> remove(String id) async => save([
    for (final w in await load())
      if (w.id != id) w,
  ]);
}
