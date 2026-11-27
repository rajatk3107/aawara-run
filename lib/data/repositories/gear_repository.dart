import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../database/app_database.dart';

/// A piece of gear with the total distance it has covered.
class GearWithDistance {
  const GearWithDistance({required this.gear, required this.totalMeters});

  final GearRow gear;

  /// `startingMeters` plus every activity recorded with this gear.
  final double totalMeters;

  bool get alertReached => totalMeters >= gear.alertMeters;
  bool get isRetired => gear.retiredAt != null;
}

/// Shoes (the only gear kind for now). Distance is always derived from
/// activities, never stored, so deleting or editing a run keeps it correct.
class GearRepository {
  GearRepository(this._db);

  final AppDatabase _db;

  Future<String> addShoe({
    required String name,
    String? brand,
    String? model,
    double startingMeters = 0,
    double alertMeters = 700000,
    bool makeDefault = false,
  }) async {
    final id = const Uuid().v4();
    await _db.transaction(() async {
      if (makeDefault) await _clearDefault();
      await _db
          .into(_db.gear)
          .insert(
            GearCompanion.insert(
              id: id,
              name: name.trim(),
              brand: Value(brand),
              model: Value(model),
              startingMeters: Value(startingMeters),
              alertMeters: Value(alertMeters),
              isDefault: Value(makeDefault),
              createdAt: DateTime.now(),
            ),
          );
    });
    return id;
  }

  Future<void> update(GearRow row) async {
    await _db.transaction(() async {
      if (row.isDefault) await _clearDefault();
      await _db.update(_db.gear).replace(row);
    });
  }

  Future<void> setDefault(String id) async {
    await _db.transaction(() async {
      await _clearDefault();
      await (_db.update(_db.gear)..where((g) => g.id.equals(id))).write(
        const GearCompanion(isDefault: Value(true)),
      );
    });
  }

  Future<void> retire(String id) =>
      (_db.update(_db.gear)..where((g) => g.id.equals(id))).write(
        GearCompanion(retiredAt: Value(DateTime.now())),
      );

  Future<void> unretire(String id) =>
      (_db.update(_db.gear)..where((g) => g.id.equals(id))).write(
        const GearCompanion(retiredAt: Value(null)),
      );

  /// Removes the gear. Activities that used it are kept; their gear link
  /// is cleared first so nothing points at a missing row.
  Future<void> delete(String id) async {
    await _db.transaction(() async {
      await (_db.update(_db.activities)..where((a) => a.gearId.equals(id)))
          .write(const ActivitiesCompanion(gearId: Value(null)));
      await (_db.delete(_db.gear)..where((g) => g.id.equals(id))).go();
    });
  }

  /// The default shoe for new activities, ignoring retired ones.
  Future<GearRow?> defaultShoe() {
    return (_db.select(_db.gear)
          ..where((g) => g.isDefault.equals(true) & g.retiredAt.isNull()))
        .getSingleOrNull();
  }

  Future<GearRow?> byId(String id) =>
      (_db.select(_db.gear)..where((g) => g.id.equals(id))).getSingleOrNull();

  /// Shoes with their total distance, active first then by name.
  Stream<List<GearWithDistance>> watchShoes({bool includeRetired = false}) {
    final used = _db.activities.distanceMeters.sum();
    final query =
        _db.select(_db.gear).join([
            leftOuterJoin(
              _db.activities,
              _db.activities.gearId.equalsExp(_db.gear.id),
              useColumns: false,
            ),
          ])
          ..addColumns([used])
          ..groupBy([_db.gear.id])
          ..orderBy([
            OrderingTerm.asc(_db.gear.retiredAt.isNotNull()),
            OrderingTerm.asc(_db.gear.name),
          ]);
    if (!includeRetired) query.where(_db.gear.retiredAt.isNull());

    return query.watch().map(
      (rows) => [
        for (final r in rows)
          GearWithDistance(
            gear: r.readTable(_db.gear),
            totalMeters:
                r.readTable(_db.gear).startingMeters + (r.read(used) ?? 0),
          ),
      ],
    );
  }

  Future<void> _clearDefault() =>
      (_db.update(_db.gear)..where((g) => g.isDefault.equals(true))).write(
        const GearCompanion(isDefault: Value(false)),
      );
}
