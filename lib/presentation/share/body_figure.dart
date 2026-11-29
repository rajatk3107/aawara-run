import 'package:flutter/material.dart';
import 'package:path_parsing/path_parsing.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/engines/muscle_map.dart';
import 'body_paths.dart';

/// An anatomical body, front or back, with the worked muscles lit in
/// lime; the stronger the colour, the more sets went into that muscle.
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

  /// Width / height of the figure.
  static const double aspect = 0.53;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: height * aspect,
    height: height,
    child: CustomPaint(painter: BodyPainter(muscles, back: back)),
  );
}

/// Which muscle group each drawn part belongs to; null for the parts that
/// are never highlighted (head, hands, knees…).
Muscle? _muscleFor(String slug) => switch (slug) {
  'chest' => Muscle.chest,
  'deltoids' => Muscle.shoulders,
  'biceps' => Muscle.biceps,
  'triceps' => Muscle.triceps,
  'forearm' => Muscle.forearms,
  'abs' => Muscle.abs,
  'obliques' => Muscle.obliques,
  'trapezius' => Muscle.traps,
  'upper-back' => Muscle.upperBack,
  'lower-back' => Muscle.lowerBack,
  'gluteal' => Muscle.glutes,
  'quadriceps' || 'adductors' => Muscle.quads,
  'hamstring' => Muscle.hamstrings,
  'calves' || 'tibialis' => Muscle.calves,
  _ => null,
};

class _Part {
  const _Part(this.slug, this.muscle, this.path);
  final String slug;
  final Muscle? muscle;
  final Path path;
}

class _View {
  const _View(this.outline, this.parts, this.bounds);
  final Path outline;
  final List<_Part> parts;
  final Rect bounds;
}

/// Parsed once per side; the SVG data is large.
final Map<bool, _View> _views = {};

_View _view(bool back) => _views[back] ??= _build(back);

_View _build(bool back) {
  // The back view lives at x 724..1448 of the source drawing.
  final shift = back ? const Offset(-724, 0) : Offset.zero;
  final outline = _parse(back ? bodyOutlineBack : bodyOutlineFront, shift);
  final parts = [
    for (final (slug, paths) in back ? bodyPartsBack : bodyPartsFront)
      for (final d in paths) _Part(slug, _muscleFor(slug), _parse(d, shift)),
  ];
  return _View(outline, parts, outline.getBounds());
}

Path _parse(String d, Offset shift) {
  final sink = _PathSink();
  writeSvgPathDataToPath(d, sink);
  return shift == Offset.zero ? sink.path : sink.path.shift(shift);
}

class _PathSink extends PathProxy {
  final path = Path();

  @override
  void moveTo(double x, double y) => path.moveTo(x, y);

  @override
  void lineTo(double x, double y) => path.lineTo(x, y);

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) => path.cubicTo(x1, y1, x2, y2, x3, y3);

  @override
  void close() => path.close();
}

class BodyPainter extends CustomPainter {
  BodyPainter(this.muscles, {this.back = false});

  final Map<Muscle, double> muscles;
  final bool back;

  /// The body between and around the muscles (the gaps read as definition).
  static const _body = Color(0xFF26282E);

  /// A muscle that wasn't worked.
  static const _idle = Color(0xFF5B5F6A);

  /// Head, hands, knees and the like.
  static const _bare = Color(0xFF4A4E58);
  static const _hair = Color(0xFF1C1D21);

  @override
  void paint(Canvas canvas, Size size) {
    final view = _view(back);
    final b = view.bounds;
    final scale = (size.width / b.width) < (size.height / b.height)
        ? size.width / b.width
        : size.height / b.height;
    canvas.save();
    canvas.translate(
      (size.width - b.width * scale) / 2,
      (size.height - b.height * scale) / 2,
    );
    canvas.scale(scale);
    canvas.translate(-b.left, -b.top);

    canvas.drawPath(view.outline, Paint()..color = _body);
    for (final part in view.parts) {
      final m = part.muscle;
      final Color fill;
      if (part.slug == 'hair') {
        fill = _hair;
      } else if (m == null) {
        fill = _bare;
      } else {
        final v = (muscles[m] ?? 0).clamp(0.0, 1.0);
        fill = v <= 0
            ? _idle
            : Color.lerp(_idle, AppColors.lime, 0.25 + 0.75 * v * v)!;
      }
      canvas.drawPath(part.path, Paint()..color = fill);
    }
    canvas.drawPath(
      view.outline,
      Paint()
        ..color = const Color(0xFF15161A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 / scale,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(BodyPainter old) =>
      old.back != back || !_sameMap(old.muscles, muscles);

  static bool _sameMap(Map<Muscle, double> a, Map<Muscle, double> b) =>
      a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
}
