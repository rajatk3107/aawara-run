import '../../domain/models/share_data.dart';

/// The share-card designs. Most are stickers on a transparent background;
/// [isOpaque] ones fill the whole 1080×1920 frame.
enum ShareTemplate {
  statsLine('Stats line'),
  statsGrid('Stats grid'),
  routeStats('Route + stats'),
  routeOnly('Route only'),
  prMedal('PR medal'),
  splits('Splits'),
  ticket('Ticket'),
  chips('Stat chips'),
  mapCard('Map card'),
  story('Story');

  const ShareTemplate(this.label);

  final String label;

  bool get isOpaque => this == mapCard || this == story;

  bool _availableFor(ShareData d) => switch (this) {
        routeStats || routeOnly || mapCard => d.route.length >= 2,
        prMedal => d.prs.isNotEmpty,
        splits => d.splits.length >= 2,
        _ => true,
      };

  /// The templates that have something to show for [d], in display order.
  static List<ShareTemplate> availableFor(ShareData d) =>
      [for (final t in values) if (t._availableFor(d)) t];
}
