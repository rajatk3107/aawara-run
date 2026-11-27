import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/progress_engine.dart';

/// "1h 05m" or "50m".
String hoursMinutes(double seconds) {
  final total = (seconds / 60).round();
  final h = total ~/ 60, m = total % 60;
  return h == 0 ? '${m}m' : '${h}h ${m.toString().padLeft(2, '0')}m';
}

/// A metric total in words: "8.0 km", "50m", "120 m", "2 activities".
String formatMetric(ProgressMetric metric, double value,
        {bool useMiles = false}) =>
    switch (metric) {
      ProgressMetric.distance =>
        '${Fmt.distance(value, useMiles: useMiles, decimals: 1)} '
            '${Fmt.unitLabelLower(useMiles: useMiles)}',
      ProgressMetric.time => hoursMinutes(value),
      ProgressMetric.elevation => '${value.round()} m',
      ProgressMetric.count =>
        '${value.round()} ${value.round() == 1 ? 'activity' : 'activities'}',
    };

/// "10.0 km · ▲ 3.0 km vs previous".
String compareSummary(ProgressMetric metric, double current, double previous,
    {bool useMiles = false}) {
  final now = formatMetric(metric, current, useMiles: useMiles);
  final delta = current - previous;
  if (delta.abs() < 1e-9) return '$now · same as previous';
  final arrow = delta > 0 ? '▲' : '▼';
  return '$now · $arrow ${formatMetric(metric, delta.abs(), useMiles: useMiles)}'
      ' vs previous';
}

/// The same facts moved forward by [weeks], so the window before the
/// current one lines up week for week under it.
List<ActivityFacts> shiftWeeks(List<ActivityFacts> facts, int weeks) => [
      for (final f in facts)
        ActivityFacts(
          id: f.id,
          startedAt: DateTime(f.startedAt.year, f.startedAt.month,
              f.startedAt.day + weeks * 7, f.startedAt.hour, f.startedAt.minute),
          distanceMeters: f.distanceMeters,
          moving: f.moving,
          elevationGain: f.elevationGain,
          sport: f.sport,
        ),
    ];

/// Weekly bars, newest on the right, with an optional ghost series for the
/// previous window.
class ProgressChart extends StatelessWidget {
  const ProgressChart({
    super.key,
    required this.current,
    this.previous,
    this.height = 150,
  });

  final List<Bucket> current;
  final List<Bucket>? previous;
  final double height;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('d MMM');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: height,
          child: CustomPaint(
            painter: _BarsPainter(current, previous),
          ),
        ),
        const SizedBox(height: 6),
        if (current.isNotEmpty)
          Row(
            children: [
              Text(fmt.format(current.first.weekStart), style: AppText.caption),
              const Spacer(),
              Text('This week', style: AppText.caption),
            ],
          ),
      ],
    );
  }
}

class _BarsPainter extends CustomPainter {
  _BarsPainter(this.current, this.previous);

  final List<Bucket> current;
  final List<Bucket>? previous;

  @override
  void paint(Canvas canvas, Size size) {
    if (current.isEmpty) return;
    var max = 0.0;
    for (final b in [...current, ...?previous]) {
      if (b.value > max) max = b.value;
    }
    final n = current.length;
    final slot = size.width / n;
    final barWidth = (slot * 0.62).clamp(2.0, 22.0);
    final base = Paint()..color = AppColors.chartTrack;
    final bar = Paint()..color = AppColors.limeDim;
    final last = Paint()..color = AppColors.lime;
    final ghost = Paint()
      ..color = AppColors.textTertiary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    double heightOf(double v) =>
        max <= 0 ? 0 : (size.height - 4) * (v / max);

    for (var i = 0; i < n; i++) {
      final cx = slot * i + slot / 2;
      final left = cx - barWidth / 2;
      // A faint stub keeps empty weeks visible.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(left, size.height - 2, barWidth, 2),
            const Radius.circular(1)),
        base,
      );
      final h = heightOf(current[i].value);
      if (h > 0) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(left, size.height - h, barWidth, h),
              const Radius.circular(3)),
          i == n - 1 ? last : bar,
        );
      }
      final prev = previous;
      if (prev != null && i < prev.length) {
        final ph = heightOf(prev[i].value);
        if (ph > 0) {
          canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromLTWH(left, size.height - ph, barWidth, ph),
                const Radius.circular(3)),
            ghost,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) =>
      old.current != current || old.previous != previous;
}
