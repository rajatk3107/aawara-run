import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../domain/engines/route_privacy.dart';
import 'tile_sources.dart';

/// Downloads one tile; null when it can't be had.
typedef TileFetch = Future<Uint8List?> Function(String url);

/// A map picture for a route, with the projection to draw on it.
class StaticMap {
  const StaticMap({
    required this.image,
    required this.size,
    required this.project,
    required this.attribution,
  });

  /// [size] × pixel ratio.
  final ui.Image image;

  /// Logical size the map was laid out for.
  final Size size;

  /// Latitude/longitude → logical offset within [size].
  final Offset Function(double lat, double lon) project;

  /// The tile credit to print on the card.
  final String attribution;
}

/// What a share card needs a map for. Value equality so providers cache it.
class StaticMapKey {
  const StaticMapKey(
    this.activityId,
    this.size,
    this.sourceId, [
    this.padding = const EdgeInsets.all(28),
  ]);

  final String activityId;
  final Size size;
  final String sourceId;
  final EdgeInsets padding;

  @override
  bool operator ==(Object other) =>
      other is StaticMapKey &&
      other.activityId == activityId &&
      other.size == size &&
      other.sourceId == sourceId &&
      other.padding == padding;

  @override
  int get hashCode => Object.hash(activityId, size, sourceId, padding);
}

/// Stitches web-mercator tiles into one image framing a route. All or
/// nothing: if any tile is missing the caller gets null and draws its own
/// background instead of a half-finished map.
class StaticMapRenderer {
  StaticMapRenderer(this.fetch);

  final TileFetch fetch;

  /// Decoded tiles, shared between cards. Bounded so memory stays flat.
  final _tiles = <String, ui.Image>{};
  static const _maxTiles = 160;

  static double _wx(double lon) => (lon + 180) / 360;

  static double _wy(double lat) {
    final s = math.sin(lat.clamp(-85.0, 85.0) * math.pi / 180);
    return 0.5 - math.log((1 + s) / (1 - s)) / (4 * math.pi);
  }

  Future<StaticMap?> render(
    List<RoutePoint> route, {
    required Size size,
    required TileSource source,
    double pixelRatio = 3,
    EdgeInsets padding = const EdgeInsets.all(28),
  }) async {
    if (route.length < 2) return null;
    var minX = double.infinity, maxX = -double.infinity;
    var minY = double.infinity, maxY = -double.infinity;
    for (final (lat, lon) in route) {
      final x = _wx(lon), y = _wy(lat);
      minX = math.min(minX, x);
      maxX = math.max(maxX, x);
      minY = math.min(minY, y);
      maxY = math.max(maxY, y);
    }
    final w = size.width * pixelRatio, h = size.height * pixelRatio;
    final availW = math.max(
      1.0,
      (size.width - padding.horizontal) * pixelRatio,
    );
    final availH = math.max(1.0, (size.height - padding.vertical) * pixelRatio);
    final spanX = math.max(maxX - minX, 1e-12);
    final spanY = math.max(maxY - minY, 1e-12);

    // World size in device pixels is 256·2^z; fit the route in the box.
    var z =
        math.log(math.min(availW / (spanX * 256), availH / (spanY * 256))) /
        math.ln2;
    z = z.clamp(1.0, source.maxZoom + 2.0);
    final tz = math.min(z.floor(), source.maxZoom);
    final world = 256 * math.pow(2, z).toDouble();
    final tile = 256 * math.pow(2, z - tz).toDouble();
    final boxCx =
        (padding.left + (size.width - padding.horizontal) / 2) * pixelRatio;
    final boxCy =
        (padding.top + (size.height - padding.vertical) / 2) * pixelRatio;
    final ox = (minX + maxX) / 2 * world - boxCx;
    final oy = (minY + maxY) / 2 * world - boxCy;

    final n = 1 << tz;
    final x0 = (ox / tile).floor(), x1 = ((ox + w - 1) / tile).floor();
    final y0 = math.max(0, (oy / tile).floor());
    final y1 = math.min(n - 1, ((oy + h - 1) / tile).floor());
    final cells = [
      for (var y = y0; y <= y1; y++)
        for (var x = x0; x <= x1; x++) (x, y),
    ];

    final layers = <String Function(int, int, int)>[
      source.urlFor,
      if (source.labelsUrlTemplate != null) source.labelsUrlFor,
    ];
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()
        ..color = source.dark
            ? const Color(0xFF1B1D22)
            : const Color(0xFFE9E9E6),
    );
    final paint = Paint()..filterQuality = FilterQuality.medium;
    for (final urlFor in layers) {
      final urls = [
        for (final (x, y) in cells) urlFor(tz, ((x % n) + n) % n, y),
      ];
      final images = await Future.wait(urls.map(_tile));
      if (images.any((i) => i == null)) {
        recorder.endRecording().dispose();
        return null;
      }
      for (var i = 0; i < cells.length; i++) {
        final (x, y) = cells[i];
        final img = images[i]!;
        canvas.drawImageRect(
          img,
          Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
          // A hair of overlap hides seams at fractional positions.
          Rect.fromLTWH(x * tile - ox, y * tile - oy, tile, tile).inflate(0.5),
          paint,
        );
      }
    }
    final picture = recorder.endRecording();
    final image = await picture.toImage(w.round(), h.round());
    picture.dispose();
    return StaticMap(
      image: image,
      size: size,
      attribution: source.attribution,
      project: (lat, lon) => Offset(
        (_wx(lon) * world - ox) / pixelRatio,
        (_wy(lat) * world - oy) / pixelRatio,
      ),
    );
  }

  Future<ui.Image?> _tile(String url) async {
    final cached = _tiles.remove(url);
    if (cached != null) return _tiles[url] = cached;
    try {
      final bytes = await fetch(url);
      if (bytes == null || bytes.isEmpty) return null;
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      _tiles[url] = frame.image;
      while (_tiles.length > _maxTiles) {
        _tiles.remove(_tiles.keys.first);
      }
      return frame.image;
    } catch (_) {
      return null;
    }
  }
}
