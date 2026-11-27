import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/maps/static_map.dart';
import '../../domain/engines/replay_timeline.dart';
import '../../domain/models/share_data.dart';
import 'share_map.dart';
import 'share_template.dart';

/// One frame of the route replay: the route drawn up to [progress] with a
/// marker, and distance, average pace and time at that moment. Painted on a
/// 360×640 design and scaled to whatever [paint] is given (the 720×1280
/// video or a preview tile).
class ReplayFramePainter extends CustomPainter {
  ReplayFramePainter({required this.data, required this.progress, this.map})
    : timeline = ReplayTimeline(data.track);

  final ShareData data;
  final double progress;
  final StaticMap? map;
  final ReplayTimeline timeline;

  static const design = Size(360, 640);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / design.width, size.height / design.height);
    final full = Offset.zero & design;
    final m = map;
    if (m != null) {
      canvas.drawImageRect(
        m.image,
        Rect.fromLTWH(
          0,
          0,
          m.image.width.toDouble(),
          m.image.height.toDouble(),
        ),
        full,
        Paint()..filterQuality = FilterQuality.medium,
      );
    } else {
      GridBackgroundPainter().paint(canvas, design);
    }

    // Scrims so the text reads on any map.
    canvas.drawRect(
      Rect.fromLTWH(0, 0, design.width, 150),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xCC000000), Color(0x00000000)],
        ).createShader(Rect.fromLTWH(0, 0, design.width, 150)),
    );
    canvas.drawRect(
      Rect.fromLTWH(0, design.height - 230, design.width, 230),
      Paint()
        ..shader =
            const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x00000000), Color(0xD9000000)],
            ).createShader(
              Rect.fromLTWH(0, design.height - 230, design.width, 230),
            ),
    );

    final project = m?.project ?? _fit(ShareTemplate.replay.mapLayout!);
    final pts = [for (final p in data.track) project(p.lat, p.lon)];
    final frame = timeline.at(progress);
    if (pts.length >= 2) {
      // The whole route, faint, then the part covered so far.
      final faint = Path()..moveTo(pts.first.dx, pts.first.dy);
      for (final p in pts.skip(1)) {
        faint.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        faint,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = const Color(0x59FFFFFF),
      );
      final here = project(frame.lat, frame.lon);
      paintRoute(
        canvas,
        [...pts.take(frame.index + 1), here],
        width: 5,
        endDots: false,
      );
      canvas.drawCircle(here, 11, Paint()..color = const Color(0x66C6F51E));
      canvas.drawCircle(here, 7.5, Paint()..color = Colors.white);
      canvas.drawCircle(here, 5, Paint()..color = AppColors.lime);
    }

    // Header: wordmark, date and name.
    _text(
      canvas,
      'AAWARA RUN',
      const Offset(24, 34),
      AppText.metric(
        size: 16,
        color: AppColors.lime,
      ).copyWith(letterSpacing: 3.5),
    );
    _text(
      canvas,
      DateFormat('d MMM y').format(data.startedAt),
      const Offset(336, 38),
      AppText.label.copyWith(fontSize: 11, color: const Color(0xCCFFFFFF)),
      alignRight: true,
    );
    _text(
      canvas,
      data.name,
      const Offset(24, 60),
      AppText.title.copyWith(fontSize: 22, color: Colors.white),
      maxWidth: 312,
    );

    // Stats at this moment.
    final panel = RRect.fromRectAndRadius(
      Rect.fromLTWH(16, design.height - 156, design.width - 32, 124),
      const Radius.circular(20),
    );
    canvas.drawRRect(panel, Paint()..color = const Color(0xD90B0C0E));
    canvas.drawRRect(
      panel,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = const Color(0x33FFFFFF),
    );
    final unit = Fmt.unitLabelLower(useMiles: data.useMiles);
    final seconds = frame.moving.inMilliseconds / 1000;
    final kmh = seconds > 0 ? frame.meters / seconds * 3.6 : 0.0;
    final stats = [
      ('DISTANCE', Fmt.distance(frame.meters, useMiles: data.useMiles), unit),
      data.sport.showsSpeed
          ? (
              'AVG SPEED',
              (data.useMiles ? kmh / 1.609344 : kmh).toStringAsFixed(1),
              data.useMiles ? 'mph' : 'km/h',
            )
          : (
              'AVG PACE',
              Fmt.pace(frame.paceSecondsPerKm, useMiles: data.useMiles),
              '/$unit',
            ),
      ('TIME', Fmt.duration(frame.moving), ''),
    ];
    final colW = (design.width - 32) / 3;
    for (var i = 0; i < stats.length; i++) {
      final (label, value, suffix) = stats[i];
      final x = 16 + colW * i + 16;
      final top = design.height - 136;
      _text(
        canvas,
        label,
        Offset(x, top),
        AppText.label.copyWith(fontSize: 10, color: const Color(0xB3FFFFFF)),
      );
      _text(
        canvas,
        value,
        Offset(x, top + 16),
        AppText.metric(size: 34, color: Colors.white),
        maxWidth: colW - 20,
      );
      if (suffix.isNotEmpty) {
        _text(
          canvas,
          suffix,
          Offset(x, top + 58),
          AppText.label.copyWith(fontSize: 11, color: const Color(0xB3FFFFFF)),
        );
      }
    }
    // Progress along the bottom of the panel.
    final barY = design.height - 48;
    final barW = design.width - 64;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(32, barY, barW, 4),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0x33FFFFFF),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(32, barY, barW * progress.clamp(0.0, 1.0), 4),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.lime,
    );
    if (m != null) {
      paintCredit(
        canvas,
        Size(design.width, design.height - 160),
        m.attribution,
      );
    }
    canvas.restore();
  }

  /// Fits the route into [layout]'s padded box (no map available).
  Offset Function(double, double) _fit(MapLayout layout) {
    final route = data.track;
    if (route.length < 2) return (_, _) => design.center(Offset.zero);
    var minLat = route.first.lat, maxLat = minLat;
    var minLon = route.first.lon, maxLon = minLon;
    for (final p in route) {
      minLat = math.min(minLat, p.lat);
      maxLat = math.max(maxLat, p.lat);
      minLon = math.min(minLon, p.lon);
      maxLon = math.max(maxLon, p.lon);
    }
    final k = math.cos((minLat + maxLat) / 2 * math.pi / 180);
    final w = math.max((maxLon - minLon) * k, 1e-9);
    final h = math.max(maxLat - minLat, 1e-9);
    final box = layout.padding.deflateRect(Offset.zero & layout.size);
    final scale = math.min(box.width / w, box.height / h);
    final dx = box.left + (box.width - w * scale) / 2;
    final dy = box.top + (box.height - h * scale) / 2;
    return (lat, lon) =>
        Offset(dx + (lon - minLon) * k * scale, dy + (maxLat - lat) * scale);
  }

  void _text(
    Canvas canvas,
    String s,
    Offset at,
    TextStyle style, {
    bool alignRight = false,
    double maxWidth = 300,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: style),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth);
    tp.paint(canvas, alignRight ? at.translate(-tp.width, 0) : at);
  }

  @override
  bool shouldRepaint(ReplayFramePainter old) =>
      old.progress != progress || old.map != map || old.data != data;
}
