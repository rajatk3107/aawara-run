import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../data/maps/static_map.dart';
import '../../domain/engines/route_privacy.dart';
import '../../domain/models/share_data.dart';
import 'replay_frame_painter.dart';
import 'share_route_painter.dart';
import 'share_template.dart';

/// The real map behind a share design, with the route on top. Shows the
/// drawn background while the tiles load, and for good when offline.
class ShareMapView extends ConsumerWidget {
  const ShareMapView({
    super.key,
    required this.activityId,
    required this.route,
    required this.layout,
    required this.sourceId,
  });

  final String activityId;
  final List<RoutePoint> route;
  final MapLayout layout;
  final String sourceId;

  static StaticMapKey keyFor(
    String activityId,
    MapLayout layout,
    String sourceId,
  ) => StaticMapKey(activityId, layout.size, sourceId, layout.padding);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final map = ref
        .watch(staticMapProvider(keyFor(activityId, layout, sourceId)))
        .valueOrNull;
    if (map == null) return DrawnMap(route: route, layout: layout);
    return SizedBox.fromSize(
      key: const Key('real-map'),
      size: layout.size,
      child: CustomPaint(painter: RealMapPainter(map, route)),
    );
  }
}

/// The offline look: an abstract street grid with the route fitted in.
class DrawnMap extends StatelessWidget {
  const DrawnMap({super.key, required this.route, required this.layout});

  final List<RoutePoint> route;
  final MapLayout layout;

  @override
  Widget build(BuildContext context) {
    return SizedBox.fromSize(
      key: const Key('drawn-map'),
      size: layout.size,
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: GridBackgroundPainter())),
          Positioned.fill(
            child: Padding(
              padding: layout.padding,
              child: CustomPaint(
                painter: ShareRoutePainter(route, strokeWidth: 5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws [map]'s image with the route projected onto it and the tile
/// credit in the corner.
class RealMapPainter extends CustomPainter {
  RealMapPainter(
    this.map,
    this.route, {
    this.credit = true,
    this.routeWidth = 5,
  });

  final StaticMap map;
  final List<RoutePoint> route;
  final bool credit;
  final double routeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final img = map.image;
    canvas.drawImageRect(
      img,
      Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble()),
      Offset.zero & size,
      Paint()..filterQuality = FilterQuality.medium,
    );
    paintRoute(canvas, [
      for (final (lat, lon) in route) map.project(lat, lon),
    ], width: routeWidth);
    if (credit) paintCredit(canvas, size, map.attribution);
  }

  @override
  bool shouldRepaint(RealMapPainter old) =>
      old.map != map || old.route != route;
}

/// A route with a dark outline so it reads on light and dark maps alike.
void paintRoute(
  Canvas canvas,
  List<Offset> pts, {
  double width = 5,
  bool endDots = true,
}) {
  if (pts.length < 2) return;
  final path = Path()..moveTo(pts.first.dx, pts.first.dy);
  for (final p in pts.skip(1)) {
    path.lineTo(p.dx, p.dy);
  }
  final stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  canvas.drawPath(
    path,
    stroke
      ..color = const Color(0x8C000000)
      ..strokeWidth = width + 3.5,
  );
  canvas.drawPath(
    path,
    stroke
      ..color = AppColors.lime
      ..strokeWidth = width,
  );
  if (!endDots) return;
  final ring = Paint()..color = const Color(0xFF0B0C0E);
  canvas.drawCircle(pts.first, width + 2.5, ring);
  canvas.drawCircle(pts.first, width, Paint()..color = AppColors.lime);
  canvas.drawCircle(pts.last, width + 2.5, ring);
  canvas.drawCircle(pts.last, width, Paint()..color = Colors.white);
}

/// The tile licence credit, small, in the bottom-right corner.
void paintCredit(Canvas canvas, Size size, String text) {
  final tp = TextPainter(
    text: TextSpan(
      text: text,
      style: const TextStyle(fontSize: 6.5, color: Color(0xE6FFFFFF)),
    ),
    textDirection: TextDirection.ltr,
    maxLines: 1,
    ellipsis: '…',
  )..layout(maxWidth: size.width - 8);
  final box = Rect.fromLTWH(
    size.width - tp.width - 6,
    size.height - tp.height - 3,
    tp.width + 6,
    tp.height + 3,
  );
  canvas.drawRect(box, Paint()..color = const Color(0x73000000));
  tp.paint(canvas, Offset(box.left + 3, box.top + 1.5));
}

/// An abstract street grid. Deliberately not a real map, used when tiles
/// are unavailable.
class GridBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.bg);
    final minor = Paint()
      ..color = AppColors.hairline.withValues(alpha: 0.55)
      ..strokeWidth = 1;
    final major = Paint()
      ..color = AppColors.hairline
      ..strokeWidth = 2.5;
    for (var x = 0.0; x < size.width; x += 30) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        (x ~/ 30) % 4 == 0 ? major : minor,
      );
    }
    for (var y = 0.0; y < size.height; y += 30) {
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        (y ~/ 30) % 5 == 0 ? major : minor,
      );
    }
    canvas.drawLine(
      Offset(0, size.height * 0.75),
      Offset(size.width, size.height * 0.2),
      major,
    );
  }

  @override
  bool shouldRepaint(GridBackgroundPainter old) => false;
}

/// The replay design at [progress], over the real map when it has loaded.
class ReplayView extends ConsumerWidget {
  const ReplayView({
    super.key,
    required this.data,
    required this.progress,
    required this.sourceId,
  });

  final ShareData data;
  final double progress;
  final String sourceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final layout = ShareTemplate.replay.mapLayout!;
    final map = ref
        .watch(
          staticMapProvider(
            ShareMapView.keyFor(data.activityId, layout, sourceId),
          ),
        )
        .valueOrNull;
    return CustomPaint(
      size: ReplayFramePainter.design,
      painter: ReplayFramePainter(data: data, progress: progress, map: map),
    );
  }
}
