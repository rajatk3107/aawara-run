import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/gps_point.dart';

/// Renders a GPS route as a glowing neon line on a dark canvas.
///
/// Deliberately not a tile map: the route is the content, and drawing it
/// directly means the widget works with zero network access and zero cached
/// tiles. A tile layer can be layered underneath when offline tiles exist.
class RouteMap extends StatelessWidget {
  const RouteMap({
    super.key,
    required this.points,
    this.height = 200,
    this.showStartMarker = true,
    this.showEndMarker = true,
    this.glow = true,
    this.strokeWidth = 2.6,
    this.color = AppColors.lime,
    this.padding = 18,
    this.background,
    this.borderRadius = AppRadius.lg,
    this.guide,
  });

  final List<TrackPoint> points;

  /// A route to follow, drawn faintly under the track.
  final List<(double, double)>? guide;
  final double height;
  final bool showStartMarker;
  final bool showEndMarker;
  final bool glow;
  final double strokeWidth;
  final Color color;
  final double padding;
  final Color? background;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        height: height,
        width: double.infinity,
        decoration: BoxDecoration(
          color: background ?? const Color(0xFF101208),
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: CustomPaint(
          painter: _RoutePainter(
            points: points,
            guide: guide ?? const [],
            color: color,
            strokeWidth: strokeWidth,
            padding: padding,
            glow: glow,
            showStartMarker: showStartMarker,
            showEndMarker: showEndMarker,
          ),
        ),
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.points,
    required this.guide,
    required this.color,
    required this.strokeWidth,
    required this.padding,
    required this.glow,
    required this.showStartMarker,
    required this.showEndMarker,
  });

  final List<TrackPoint> points;
  final List<(double, double)> guide;
  final Color color;
  final double strokeWidth;
  final double padding;
  final bool glow;
  final bool showStartMarker;
  final bool showEndMarker;

  @override
  void paint(Canvas canvas, Size size) {
    _paintGrid(canvas, size);

    final hasGuide = guide.length >= 2;
    if (points.length < 2 && !hasGuide) {
      _paintPlaceholder(canvas, size);
      return;
    }

    // Project lat/lon into the canvas, preserving aspect ratio; the guide
    // counts toward the bounds so the whole route stays in view.
    final all = [
      for (final p in points) (p.lat, p.lon),
      if (hasGuide) ...guide,
    ];
    var minLat = all.first.$1, maxLat = all.first.$1;
    var minLon = all.first.$2, maxLon = all.first.$2;
    for (final (lat, lon) in all) {
      if (lat < minLat) minLat = lat;
      if (lat > maxLat) maxLat = lat;
      if (lon < minLon) minLon = lon;
      if (lon > maxLon) maxLon = lon;
    }

    final latSpan = math.max(maxLat - minLat, 1e-7);
    final lonSpan = math.max(maxLon - minLon, 1e-7);

    // Longitude degrees are shorter than latitude degrees by cos(lat).
    final cosLat = math.cos((minLat + maxLat) / 2 * math.pi / 180);
    final widthUnits = lonSpan * cosLat;
    final heightUnits = latSpan;

    final availW = size.width - padding * 2;
    final availH = size.height - padding * 2;
    final scale = math.min(availW / widthUnits, availH / heightUnits);

    final drawnW = widthUnits * scale;
    final drawnH = heightUnits * scale;
    final offsetX = (size.width - drawnW) / 2;
    final offsetY = (size.height - drawnH) / 2;

    Offset projectLatLon(double lat, double lon) => Offset(
      offsetX + (lon - minLon) * cosLat * scale,
      // Latitude increases north, canvas y increases down.
      offsetY + (maxLat - lat) * scale,
    );
    Offset project(TrackPoint p) => projectLatLon(p.lat, p.lon);

    if (hasGuide) {
      final g = Path();
      final g0 = projectLatLon(guide.first.$1, guide.first.$2);
      g.moveTo(g0.dx, g0.dy);
      for (final (lat, lon) in guide.skip(1)) {
        final o = projectLatLon(lat, lon);
        g.lineTo(o.dx, o.dy);
      }
      canvas.drawPath(
        g,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    if (points.length < 2) return;

    final path = Path();
    final first = project(points.first);
    path.moveTo(first.dx, first.dy);
    for (var i = 1; i < points.length; i++) {
      final o = project(points[i]);
      path.lineTo(o.dx, o.dy);
    }

    if (glow) {
      // Layered strokes approximate a neon bloom without a blur filter cost.
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.10)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 7
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth * 3.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    if (showStartMarker) {
      _paintMarker(canvas, first, color, filled: true);
    }
    if (showEndMarker) {
      final last = project(points.last);
      _paintMarker(canvas, last, Colors.white, filled: false);
    }
  }

  void _paintMarker(
    Canvas canvas,
    Offset at,
    Color markerColor, {
    required bool filled,
  }) {
    canvas.drawCircle(
      at,
      7,
      Paint()..color = markerColor.withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      at,
      4,
      Paint()
        ..color = filled ? markerColor : AppColors.bg
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      at,
      4,
      Paint()
        ..color = markerColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
  }

  void _paintGrid(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.028)
      ..strokeWidth = 1;
    const step = 34.0;
    for (var x = 0.0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _paintPlaceholder(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.textTertiary.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final center = Offset(size.width / 2, size.height / 2);
    final path = Path()
      ..moveTo(center.dx - 40, center.dy + 14)
      ..quadraticBezierTo(
        center.dx - 10,
        center.dy - 34,
        center.dx + 12,
        center.dy - 4,
      )
      ..quadraticBezierTo(
        center.dx + 30,
        center.dy + 18,
        center.dx + 46,
        center.dy - 12,
      );
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _RoutePainter oldDelegate) {
    return oldDelegate.points.length != points.length ||
        oldDelegate.color != color ||
        oldDelegate.glow != glow;
  }
}

/// A compact sparkline for pace/elevation trends.
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    this.height = 48,
    this.color = AppColors.lime,
    this.fill = true,
    this.strokeWidth = 1.8,
  });

  final List<double> values;
  final double height;
  final Color color;
  final bool fill;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SparkPainter(
          values: values,
          color: color,
          fill: fill,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _SparkPainter extends CustomPainter {
  _SparkPainter({
    required this.values,
    required this.color,
    required this.fill,
    required this.strokeWidth,
  });

  final List<double> values;
  final Color color;
  final bool fill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    var min = values.reduce(math.min);
    var max = values.reduce(math.max);
    if ((max - min).abs() < 1e-6) {
      min -= 1;
      max += 1;
    }

    final dx = size.width / (values.length - 1);
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final x = i * dx;
      final norm = (values[i] - min) / (max - min);
      final y = size.height - norm * (size.height - 4) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (fill) {
      final fillPath = Path.from(path)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        fillPath,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0.28),
              color.withValues(alpha: 0.0),
            ],
          ).createShader(Offset.zero & size),
      );
    }

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _SparkPainter oldDelegate) =>
      oldDelegate.values.length != values.length || oldDelegate.color != color;
}
