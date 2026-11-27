/// Canonical distance definitions used across milestones, splits and PRs.
class Distances {
  const Distances._();

  static const double km = 1000.0;
  static const double mile = 1609.344;

  /// The default milestone ladder: 1 km, 1 mi, 2 km, 3 km, 2 mi, 5 km, 10 km,
  /// then every whole kilometre and every whole mile beyond that.
  static const List<MilestoneSpec> defaultMilestones = [
    MilestoneSpec(1000, '1K'),
    MilestoneSpec(1609.344, '1MI'),
    MilestoneSpec(2000, '2K'),
    MilestoneSpec(3000, '3K'),
    MilestoneSpec(3218.688, '2MI'),
    MilestoneSpec(5000, '5K'),
    MilestoneSpec(10000, '10K'),
  ];

  /// Distances tracked as personal records by default.
  static const List<PrDistance> defaultPrDistances = [
    PrDistance(400, '400M'),
    PrDistance(804.672, '½MI'),
    PrDistance(1000, '1K'),
    PrDistance(1609.344, '1MI'),
    PrDistance(2000, '2K'),
    PrDistance(3000, '3K'),
    PrDistance(3218.688, '2MI'),
    PrDistance(5000, '5K'),
    PrDistance(10000, '10K'),
    PrDistance(15000, '15K'),
    PrDistance(16093.44, '10MI'),
    PrDistance(20000, '20K'),
    PrDistance(21097.5, 'HALF'),
    PrDistance(30000, '30K'),
    PrDistance(42195, 'MARATHON'),
  ];

  /// Expands the ladder with every whole km/mile beyond the fixed entries.
  static List<MilestoneSpec> expandMilestones(
    double totalMeters, {
    List<MilestoneSpec> base = defaultMilestones,
    bool includeWholeKm = true,
    bool includeWholeMile = true,
  }) {
    final out = <MilestoneSpec>[...base];
    final seen = base.map((m) => m.meters.round()).toSet();

    if (includeWholeKm) {
      var km = 11;
      while (km * 1000.0 <= totalMeters + 1) {
        final m = (km * 1000.0).round();
        if (seen.add(m)) out.add(MilestoneSpec(km * 1000.0, '${km}K'));
        km++;
      }
    }
    if (includeWholeMile) {
      var mi = 3;
      while (mi * mile <= totalMeters + 1) {
        final m = (mi * mile).round();
        if (seen.add(m)) out.add(MilestoneSpec(mi * mile, '${mi}MI'));
        mi++;
      }
    }
    out.sort((a, b) => a.meters.compareTo(b.meters));
    return out;
  }

  static String labelFor(double meters) {
    if ((meters - 400).abs() < 1) return '400M';
    if ((meters - 804.672).abs() < 1) return '½MI';
    if ((meters - 21097.5).abs() < 1) return 'HALF';
    if ((meters - 42195).abs() < 1) return 'MARATHON';
    if ((meters - 1000).abs() < 1) return '1K';
    if ((meters - 1609.344).abs() < 1) return '1MI';
    if ((meters - 2000).abs() < 1) return '2K';
    if ((meters - 3000).abs() < 1) return '3K';
    if ((meters - 3218.688).abs() < 1) return '2MI';
    if ((meters - 5000).abs() < 1) return '5K';
    if ((meters - 10000).abs() < 1) return '10K';
    if (meters % 1609.344 < 1) return '${(meters / 1609.344).round()}MI';
    return '${(meters / 1000).round()}K';
  }
}

class MilestoneSpec {
  const MilestoneSpec(this.meters, this.label);
  final double meters;
  final String label;
}

class PrDistance {
  const PrDistance(this.meters, this.label);
  final double meters;
  final String label;
}
