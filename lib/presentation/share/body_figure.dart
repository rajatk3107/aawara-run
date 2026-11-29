import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/engines/muscle_map.dart';

/// A stylised body, front or back, with worked muscles lit in lime; the
/// stronger the colour, the more sets went into that muscle.
class BodyFigure extends StatelessWidget {
  const BodyFigure({
    super.key,
    required this.muscles,
    this.back = false,
    this.height = 260,
  });

  /// 0..1 per muscle, from [MuscleMap.of].
  final Map<Muscle, double> muscles;
  final bool back;
  final double height;

  /// Width / height of the drawing.
  static const double aspect = _w / _h;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: height * aspect,
    height: height,
    child: CustomPaint(painter: BodyPainter(muscles, back: back)),
  );
}

const double _w = 120, _h = 244;

class BodyPainter extends CustomPainter {
  BodyPainter(this.muscles, {this.back = false});

  final Map<Muscle, double> muscles;
  final bool back;

  static const _skin = Color(0xFF2A2C33);
  static const _idle = Color(0xFF454954);
  static const _edge = Color(0xFF15161A);

  @override
  void paint(Canvas canvas, Size size) {
    final scale = (size.width / _w) < (size.height / _h)
        ? size.width / _w
        : size.height / _h;
    canvas.save();
    canvas.translate(
      (size.width - _w * scale) / 2,
      (size.height - _h * scale) / 2,
    );
    canvas.scale(scale);

    final skin = Paint()..color = _skin;
    final edge = Paint()
      ..color = _edge
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    for (final p in _silhouette()) {
      canvas.drawPath(p, skin);
    }
    for (final (muscle, path) in back ? _backRegions() : _frontRegions()) {
      final v = muscles[muscle] ?? 0;
      final fill = v <= 0
          ? _idle
          : Color.lerp(
              _idle,
              AppColors.lime,
              0.2 + 0.8 * v.clamp(0, 1) * v.clamp(0, 1),
            )!;
      canvas.drawPath(path, Paint()..color = fill);
      canvas.drawPath(path, edge);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(BodyPainter old) =>
      old.back != back || !_sameMap(old.muscles, muscles);

  static bool _sameMap(Map<Muscle, double> a, Map<Muscle, double> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

  // ── geometry (in a 120 × 244 box, figure facing the viewer) ──────────

  static Path _rr(double l, double t, double w, double h, double r) =>
      Path()..addRRect(RRect.fromLTRBR(l, t, l + w, t + h, Radius.circular(r)));

  static Path _oval(double l, double t, double w, double h) =>
      Path()..addOval(Rect.fromLTWH(l, t, w, h));

  /// [l] mirrored across the centre line.
  static double _m(double l, double w) => _w - l - w;

  static List<Path> _pair(Path Function(double l) shape, double l, double w) =>
      [shape(l), shape(_m(l, w))];

  static List<Path> _silhouette() => [
    Path()..addOval(Rect.fromCircle(center: const Offset(60, 18), radius: 13)),
    _rr(53, 28, 14, 12, 4),
    _rr(37, 38, 46, 76, 13),
    ..._pair((l) => _rr(l, 42, 16, 48, 8), 22, 16),
    ..._pair((l) => _rr(l, 88, 14, 40, 7), 17, 14),
    ..._pair((l) => _oval(l, 126, 12, 13), 17, 12),
    ..._pair((l) => _rr(l, 108, 20, 66, 10), 39, 20),
    ..._pair((l) => _rr(l, 172, 16, 58, 8), 42, 16),
    ..._pair((l) => _oval(l, 226, 20, 10), 39, 20),
  ];

  static List<(Muscle, Path)> _both(
    Muscle m,
    Path Function(double l) shape,
    double l,
    double w,
  ) => [for (final p in _pair(shape, l, w)) (m, p)];

  static List<(Muscle, Path)> _frontRegions() => [
    ..._both(Muscle.shoulders, (l) => _oval(l, 40, 17, 18), 25, 17),
    ..._both(Muscle.chest, (l) => _rr(l, 44, 19, 22, 7), 40, 19),
    ..._both(Muscle.biceps, (l) => _rr(l, 60, 11, 27, 5), 24, 11),
    ..._both(Muscle.forearms, (l) => _rr(l, 92, 10, 32, 5), 19, 10),
    for (final top in [70.0, 82.0, 94.0])
      ..._both(Muscle.abs, (l) => _rr(l, top, 9, 10, 3), 50, 9),
    ..._both(Muscle.obliques, (l) => _rr(l, 70, 7, 34, 3), 41, 7),
    ..._both(Muscle.quads, (l) => _rr(l, 114, 16, 52, 8), 41, 16),
    ..._both(Muscle.calves, (l) => _rr(l, 180, 11, 40, 5), 45, 11),
  ];

  static List<(Muscle, Path)> _backRegions() => [
    (
      Muscle.traps,
      Path()
        ..moveTo(50, 36)
        ..lineTo(70, 36)
        ..lineTo(78, 46)
        ..lineTo(66, 58)
        ..lineTo(54, 58)
        ..lineTo(42, 46)
        ..close(),
    ),
    ..._both(Muscle.shoulders, (l) => _oval(l, 40, 17, 18), 25, 17),
    (
      Muscle.upperBack,
      Path()
        ..moveTo(41, 52)
        ..lineTo(57, 60)
        ..lineTo(57, 92)
        ..lineTo(47, 88)
        ..lineTo(41, 72)
        ..close(),
    ),
    (
      Muscle.upperBack,
      Path()
        ..moveTo(79, 52)
        ..lineTo(63, 60)
        ..lineTo(63, 92)
        ..lineTo(73, 88)
        ..lineTo(79, 72)
        ..close(),
    ),
    (Muscle.lowerBack, _rr(50, 92, 20, 17, 4)),
    ..._both(Muscle.triceps, (l) => _rr(l, 58, 11, 29, 5), 24, 11),
    ..._both(Muscle.forearms, (l) => _rr(l, 92, 10, 32, 5), 19, 10),
    ..._both(Muscle.glutes, (l) => _rr(l, 110, 18, 25, 9), 41, 18),
    ..._both(Muscle.hamstrings, (l) => _rr(l, 137, 15, 33, 7), 42, 15),
    ..._both(Muscle.calves, (l) => _oval(l, 178, 13, 34), 43, 13),
  ];
}
