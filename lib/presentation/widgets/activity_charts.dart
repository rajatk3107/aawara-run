import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart' as domain;

/// A filled area chart with gridlines, axis labels and an optional dashed
/// average line — the style Strava uses for pace and elevation.
///
/// The y-axis is inverted for pace (faster = higher) so the shape reads the
/// same way as Strava's pace chart.
class AreaChart extends StatelessWidget {
  const AreaChart({
    super.key,
    required this.points,
    required this.height,
    this.color = AppColors.lime,
    this.averageValue,
    this.invertY = false,
    this.yLabelBuilder,
    this.xLabelBuilder,
    this.yTicks = 5,
    this.xTicks = 4,
    this.totalDistanceMeters = 0,
    this.unitLabel = 'km',
    this.useMiles = false,
    this.minRange,
  });

  /// (distance in metres, value) pairs.
  final List<(double, double)> points;
  final double height;
  final Color color;
  final double? averageValue;

  /// When true, lower values render higher (used for pace).
  final bool invertY;

  final String Function(double)? yLabelBuilder;
  final String Function(double)? xLabelBuilder;
  final int yTicks;
  final int xTicks;
  final double totalDistanceMeters;
  final String unitLabel;
  final bool useMiles;

  /// Smallest span the y-axis will show, centred on the data.
  ///
  /// Without this a near-constant series (a steady-pace run) produces a
  /// sub-second range, and every axis label rounds to the same value.
  final double? minRange;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return SizedBox(
        height: height,
        child: Center(
          child: Text(
            'Not enough data',
            style: AppText.caption.copyWith(fontSize: 11),
          ),
        ),
      );
    }

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _AreaChartPainter(
          points: points,
          color: color,
          averageValue: averageValue,
          invertY: invertY,
          yLabelBuilder: yLabelBuilder,
          xLabelBuilder: xLabelBuilder,
          yTicks: yTicks,
          xTicks: xTicks,
          totalDistanceMeters: totalDistanceMeters,
          unitLabel: unitLabel,
          useMiles: useMiles,
          minRange: minRange,
        ),
      ),
    );
  }
}

class _AreaChartPainter extends CustomPainter {
  _AreaChartPainter({
    required this.points,
    required this.color,
    required this.averageValue,
    required this.invertY,
    required this.yLabelBuilder,
    required this.xLabelBuilder,
    required this.yTicks,
    required this.xTicks,
    required this.totalDistanceMeters,
    required this.unitLabel,
    required this.useMiles,
    this.minRange,
  });

  final List<(double, double)> points;
  final Color color;
  final double? averageValue;
  final bool invertY;
  final String Function(double)? yLabelBuilder;
  final String Function(double)? xLabelBuilder;
  final int yTicks;
  final int xTicks;
  final double totalDistanceMeters;
  final String unitLabel;
  final bool useMiles;
  final double? minRange;

  static const double _leftGutter = 44;
  static const double _bottomGutter = 22;
  static const double _topPad = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final plot = Rect.fromLTRB(
      _leftGutter,
      _topPad,
      size.width - 4,
      size.height - _bottomGutter,
    );
    if (plot.width <= 0 || plot.height <= 0) return;

    var minV = points.map((p) => p.$2).reduce(math.min);
    var maxV = points.map((p) => p.$2).reduce(math.max);

    // Include the average line in the range so it is always visible.
    final avg = averageValue;
    if (avg != null && avg > 0) {
      minV = math.min(minV, avg);
      maxV = math.max(maxV, avg);
    }

    if ((maxV - minV).abs() < 1e-6) {
      minV -= 1;
      maxV += 1;
    }

    // Widen a too-narrow range around its midpoint so the axis labels stay
    // distinguishable.
    final floor = minRange;
    if (floor != null && (maxV - minV) < floor) {
      final mid = (maxV + minV) / 2;
      minV = mid - floor / 2;
      maxV = mid + floor / 2;
    }
    // Breathing room so the line does not touch the frame.
    final pad = (maxV - minV) * 0.12;
    minV -= pad;
    maxV += pad;

    final maxX = totalDistanceMeters > 0
        ? totalDistanceMeters
        : points.map((p) => p.$1).reduce(math.max);

    double xFor(double meters) =>
        plot.left + (maxX <= 0 ? 0 : (meters / maxX)) * plot.width;

    double yFor(double value) {
      final norm = (value - minV) / (maxV - minV);
      final clamped = norm.clamp(0.0, 1.0);
      return invertY
          ? plot.top + clamped * plot.height
          : plot.bottom - clamped * plot.height;
    }

    _paintGrid(canvas, plot, minV, maxV, maxX);
    _paintArea(canvas, plot, xFor, yFor);
    if (avg != null && avg > 0) _paintAverage(canvas, plot, yFor(avg));
  }

  void _paintGrid(
    Canvas canvas,
    Rect plot,
    double minV,
    double maxV,
    double maxX,
  ) {
    final grid = Paint()
      ..color = Colors.white.withValues(alpha: 0.07)
      ..strokeWidth = 1;

    // Horizontal gridlines + y labels.
    for (var i = 0; i <= yTicks; i++) {
      final t = i / yTicks;
      final y = plot.bottom - t * plot.height;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);

      final value = minV + (maxV - minV) * t;
      final label = yLabelBuilder?.call(value) ?? value.toStringAsFixed(0);
      _text(
        canvas,
        label,
        Offset(plot.left - 6, y),
        align: _Align.right,
        style: AppText.caption.copyWith(fontSize: 9),
      );
    }

    // Vertical gridlines + x labels.
    for (var i = 0; i <= xTicks; i++) {
      final t = i / xTicks;
      final x = plot.left + t * plot.width;
      canvas.drawLine(Offset(x, plot.top), Offset(x, plot.bottom), grid);

      if (i == 0) continue;
      final meters = maxX * t;
      // Round to one decimal so adjacent ticks never collapse to the same
      // label (e.g. "1 km" twice on a 2 km run).
      final label = xLabelBuilder?.call(meters) ??
          '${Fmt.distance(meters, useMiles: useMiles, decimals: 1)} $unitLabel';
      _text(
        canvas,
        label,
        Offset(x, plot.bottom + 6),
        align: _Align.center,
        style: AppText.caption.copyWith(fontSize: 9),
      );
    }
  }

  void _paintArea(
    Canvas canvas,
    Rect plot,
    double Function(double) xFor,
    double Function(double) yFor,
  ) {
    final line = Path();
    for (var i = 0; i < points.length; i++) {
      final x = xFor(points[i].$1);
      final y = yFor(points[i].$2);
      if (i == 0) {
        line.moveTo(x, y);
      } else {
        line.lineTo(x, y);
      }
    }

    final fill = Path.from(line)
      ..lineTo(xFor(points.last.$1), plot.bottom)
      ..lineTo(xFor(points.first.$1), plot.bottom)
      ..close();

    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            color.withValues(alpha: 0.55),
            color.withValues(alpha: 0.10),
          ],
        ).createShader(plot),
    );

    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeJoin = StrokeJoin.round,
    );
  }

  void _paintAverage(Canvas canvas, Rect plot, double y) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.55)
      ..strokeWidth = 1.2;

    // Dashed line.
    const dash = 5.0;
    const gap = 4.0;
    var x = plot.left;
    while (x < plot.right) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + dash, plot.right), y),
        paint,
      );
      x += dash + gap;
    }
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at, {
    required _Align align,
    required TextStyle style,
  }) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    final dx = switch (align) {
      _Align.left => at.dx,
      _Align.center => at.dx - tp.width / 2,
      _Align.right => at.dx - tp.width,
    };
    tp.paint(canvas, Offset(dx, at.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _AreaChartPainter old) =>
      old.points.length != points.length ||
      old.color != color ||
      old.averageValue != averageValue;
}

enum _Align { left, center, right }

/// Horizontal bar chart for splits: one row per split with a proportional bar.
class SplitBarChart extends StatelessWidget {
  const SplitBarChart({
    super.key,
    required this.splits,
    required this.useMiles,
    this.color = AppColors.lime,
  });

  final List<domain.RunSplit> splits;
  final bool useMiles;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (splits.isEmpty) return const SizedBox.shrink();

    final paces = splits
        .where((s) => !s.isPartial)
        .map((s) => s.paceSecondsPerKm)
        .toList();
    if (paces.isEmpty) return const SizedBox.shrink();

    final fastest = paces.reduce(math.min);
    final slowest = paces.reduce(math.max);
    final spread = slowest - fastest;

    return Column(
      children: [
        // Header row.
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpace.sm),
          child: Row(
            children: [
              SizedBox(
                width: 30,
                child: Text(
                  useMiles ? 'MI' : 'KM',
                  style: AppText.label.copyWith(fontSize: 9),
                ),
              ),
              SizedBox(
                width: 52,
                child: Text('PACE', style: AppText.label.copyWith(fontSize: 9)),
              ),
              const Spacer(),
              Text('ELEV', style: AppText.label.copyWith(fontSize: 9)),
            ],
          ),
        ),
        for (final split in splits)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text(
                    '${split.index}',
                    style: AppText.body.copyWith(fontSize: 12),
                  ),
                ),
                SizedBox(
                  width: 52,
                  child: Text(
                    Fmt.pace(split.paceSecondsPerKm, useMiles: useMiles),
                    style: AppText.bodyStrong.copyWith(fontSize: 12),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        // Longer bar = slower split, matching Strava.
                        final fraction = spread < 0.5
                            ? 1.0
                            : 0.35 +
                                ((split.paceSecondsPerKm - fastest) / spread) *
                                    0.65;
                        // Clamp so a tiny fraction can never produce a
                        // negative width (which throws in debug builds).
                        final width =
                            (constraints.maxWidth * fraction).clamp(2.0, constraints.maxWidth);
                        return Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            height: 14,
                            width: width,
                            decoration: BoxDecoration(
                              color: split.isPartial
                                  ? color.withValues(alpha: 0.35)
                                  : color,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                SizedBox(
                  width: 34,
                  child: Text(
                    split.elevationGain.abs() < 0.5
                        ? '0'
                        : '${split.elevationGain.round()}',
                    textAlign: TextAlign.right,
                    style: AppText.body.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
