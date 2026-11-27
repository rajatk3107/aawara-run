import 'dart:convert';

import '../../domain/models/goal.dart';
import '../database/app_database.dart';

/// Personal goals, stored as a JSON list in `user_settings` under `goals`.
class GoalRepository {
  GoalRepository(this._db);

  final AppDatabase _db;
  static const _key = 'goals';

  Future<List<Goal>> load() async {
    final row = await (_db.select(_db.userSettings)
          ..where((s) => s.key.equals(_key)))
        .getSingleOrNull();
    if (row == null) return const [];
    try {
      final list = jsonDecode(row.value) as List;
      return [
        for (final e in list) Goal.fromJson((e as Map).cast<String, Object?>()),
      ];
    } catch (_) {
      // A corrupted value must never break the Progress tab.
      return const [];
    }
  }

  Future<void> save(List<Goal> goals) =>
      _db.into(_db.userSettings).insertOnConflictUpdate(
            UserSettingsCompanion.insert(
              key: _key,
              value: jsonEncode([for (final g in goals) g.toJson()]),
            ),
          );
}
