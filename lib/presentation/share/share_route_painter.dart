import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/engines/route_privacy.dart';

/// Draws a route fitted into its box, keeping the real aspect ratio.
class ShareRoutePainter extends CustomPainter {
  ShareRoutePainter(
    this.route, {
    this.color = AppColors.lime,
    this.strokeWidth = 4,
    this.glow = true,
  });

  final List<RoutePoint> route;
  final Color color;
  final double strokeWidth;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    if (route.length < 2) return;
    var minLat = route.first.$1, maxLat = minLat;
    var minLon = route.first.$2, maxLon = minLon;
    for (final p in route) {
      minLat = math.min(minLat, p.$1);
      maxLat = math.max(maxLat, p.$1);
      minLon = math.min(minLon, p.$2);
      maxLon = math.max(maxLon, p.$2);
    }
    // Equirectangular: a degree of longitude shrinks with latitude.
    final k = math.cos((minLat + maxLat) / 2 * math.pi / 180);
    final w = math.max((maxLon - minLon) * k, 1e-9);
    final h = math.max(maxLat - minLat, 1e-9);
    final pad = strokeWidth * 2;
    final scale = math.min(
      (size.width - 2 * pad) / w,
      (size.height - 2 * pad) / h,
    );
    final dx = (size.width - w * scale) / 2;
    final dy = (size.height - h * scale) / 2;
    Offset at(RoutePoint p) =>
        Offset(dx + (p.$2 - minLon) * k * scale, dy + (maxLat - p.$1) * scale);

    final path = Path()..moveTo(at(route.first).dx, at(route.first).dy);
    for (final p in route.skip(1)) {
      final o = at(p);
      path.lineTo(o.dx, o.dy);
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (glow) {
      canvas.drawPath(
        path,
        stroke
          ..color = color.withValues(alpha: 0.28)
          ..strokeWidth = strokeWidth * 3
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }
    canvas.drawPath(
      path,
      stroke
        ..color = color
        ..strokeWidth = strokeWidth
        ..maskFilter = null,
    );
    canvas.drawCircle(
      at(route.last),
      strokeWidth * 1.3,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(ShareRoutePainter old) =>
      old.route != route || old.color != color;
}
