import '../database/app_database.dart';

/// The local athlete profile. There are no accounts; this is only used to
/// personalise the app and share cards, and weight improves calories.
class Profile {
  const Profile({
    this.displayName = defaultName,
    this.photoPath,
    this.weightKg,
  });

  static const String defaultName = 'Runner';
  static const double minWeightKg = 20;
  static const double maxWeightKg = 300;

  final String displayName;

  /// Absolute path to a copy of the photo inside the app's documents dir.
  final String? photoPath;
  final double? weightKg;

  /// One or two uppercase initials for the avatar fallback.
  String get initials {
    final parts = displayName.trim().split(RegExp(r'\s+'))
      ..removeWhere((p) => p.isEmpty);
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts.last[0] : '';
    return (first + second).toUpperCase();
  }
}

class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;

  static const _kName = 'profile.name';
  static const _kPhoto = 'profile.photo';
  static const _kWeight = 'profile.weight';

  Future<Profile> load() async {
    final rows = await (_db.select(
      _db.userSettings,
    )..where((s) => s.key.isIn([_kName, _kPhoto, _kWeight]))).get();
    final map = {for (final r in rows) r.key: r.value};
    final name = map[_kName];
    return Profile(
      displayName: (name == null || name.trim().isEmpty)
          ? Profile.defaultName
          : name,
      photoPath: map[_kPhoto],
      weightKg: double.tryParse(map[_kWeight] ?? ''),
    );
  }

  /// Throws [ArgumentError] for a blank name or a weight outside 20–300 kg.
  Future<void> save(Profile p) async {
    final name = p.displayName.trim();
    if (name.isEmpty) {
      throw ArgumentError.value(p.displayName, 'displayName', 'is blank');
    }
    final w = p.weightKg;
    if (w != null && (w < Profile.minWeightKg || w > Profile.maxWeightKg)) {
      throw ArgumentError.value(w, 'weightKg', 'must be 20–300 kg');
    }
    await _db.transaction(() async {
      await _put(_kName, name);
      await _putOrDelete(_kPhoto, p.photoPath);
      await _putOrDelete(_kWeight, w?.toString());
    });
  }

  Future<void> _put(String key, String value) => _db
      .into(_db.userSettings)
      .insertOnConflictUpdate(
        UserSettingsCompanion.insert(key: key, value: value),
      );

  Future<void> _putOrDelete(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await (_db.delete(
        _db.userSettings,
      )..where((s) => s.key.equals(key))).go();
    } else {
      await _put(key, value);
    }
  }
}
