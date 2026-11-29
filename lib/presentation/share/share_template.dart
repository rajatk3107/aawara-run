import 'package:flutter/painting.dart';

import '../../domain/engines/muscle_map.dart';
import '../../domain/models/share_data.dart';

/// Where a design draws its map, in card coordinates (the card is
/// 360×640). [padding] keeps the route clear of the design's text.
class MapLayout {
  const MapLayout(this.size, this.padding);

  final Size size;
  final EdgeInsets padding;
}

/// The share designs, in the order the grid shows them. Most are stickers
/// on a transparent background; [isOpaque] ones fill the whole frame.
enum ShareTemplate {
  prMedal('PR medal'),
  muscles('Muscles + stats'),
  musclesOnly('Muscles'),
  topExercise('Top exercise'),
  exerciseList('Exercises'),
  statsLine('Stats line'),
  statsGrid('Stats grid'),
  routeStats('Route + stats'),
  routeBehind('Stats on route'),
  bigStack('Big numbers'),
  dottedList('Dotted list'),
  chips('Stat chips'),
  sportBadge('Sport badge'),
  startTime('Start time'),
  dayStamp('Day stamp'),
  sideways('Sideways'),
  routeOnly('Route only'),
  routeWordmark('Route + name'),
  splits('Splits'),
  elevation('Elevation'),
  ticket('Ticket'),
  mapCard('Map card'),
  mapFull('Full map'),
  mapStory('Map story'),
  story('Story'),
  replay('Replay');

  const ShareTemplate(this.label);

  final String label;

  bool get isOpaque =>
      this == mapCard ||
      this == mapFull ||
      this == mapStory ||
      this == story ||
      this == replay;

  /// Exported as an animated MP4 instead of a PNG.
  bool get isVideo => this == replay;

  /// Where the real map goes, for designs that have one.
  MapLayout? get mapLayout => switch (this) {
    mapCard => const MapLayout(
      Size(360, 640),
      EdgeInsets.fromLTRB(30, 84, 30, 236),
    ),
    mapFull => const MapLayout(
      Size(360, 640),
      EdgeInsets.fromLTRB(28, 70, 28, 200),
    ),
    mapStory => const MapLayout(
      Size(312, 360),
      EdgeInsets.fromLTRB(26, 26, 26, 96),
    ),
    replay => const MapLayout(
      Size(360, 640),
      EdgeInsets.fromLTRB(30, 116, 30, 210),
    ),
    _ => null,
  };

  bool _availableFor(ShareData d) => switch (this) {
    routeStats ||
    routeOnly ||
    routeBehind ||
    sideways ||
    routeWordmark ||
    mapCard ||
    mapFull ||
    mapStory => d.route.length >= 2,
    replay => d.route.length >= 2 && d.track.length >= 2,
    prMedal => d.prs.isNotEmpty,
    muscles || musclesOnly => MuscleMap.of(d.exercises).isNotEmpty,
    topExercise => d.exercises.isNotEmpty,
    exerciseList => d.exercises.length >= 2,
    splits => d.splits.length >= 2,
    elevation => d.elevations.length >= 2 && d.elevationGain > 0,
    _ => true,
  };

  /// The templates that have something to show for [d], in display order.
  static List<ShareTemplate> availableFor(ShareData d) => [
    for (final t in values)
      if (t._availableFor(d)) t,
  ];
}
