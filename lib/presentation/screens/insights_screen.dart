import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/daniels.dart';
import '../../domain/engines/pace_zones.dart';
import '../widgets/common.dart';
import '../widgets/predictor_card.dart' show raceLabels;

/// Fitness score, race predictions, training paces and pace zones.
class InsightsScreen extends ConsumerWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fitness = ref.watch(fitnessProvider).valueOrNull;
    final history = ref.watch(fitnessHistoryProvider).valueOrNull ?? const [];
    final threshold = ref.watch(thresholdPaceProvider).valueOrNull;
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    String pace(double s) => '${Fmt.pace(s, useMiles: useMiles)} /$unit';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Insights'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xxl,
        ),
        children: [
          if (fitness == null)
            AppCard(
              child: Text(
                'Run 3 km or more to see your fitness score, predicted '
                'race times and training paces. Efforts from the last 12 '
                'weeks count.',
                style: AppText.body,
              ),
            )
          else ...[
            const SectionHeader(title: 'Fitness'),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        fitness.vdot.toStringAsFixed(1),
                        style: AppText.metric(size: 44),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      Flexible(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'fitness score (VDOT)',
                            style: AppText.caption,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    'From ${raceLabels[fitness.fromMeters] ?? '${(fitness.fromMeters / 1000).toStringAsFixed(1)} km'}'
                    ' in ${Fmt.duration(fitness.fromTime)} on '
                    '${DateFormat('d MMM y').format(fitness.fromDate)}',
                    style: AppText.caption,
                  ),
                  if (history.length >= 2) ...[
                    const SizedBox(height: AppSpace.md),
                    SizedBox(
                      height: 56,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _Sparkline([for (final h in history) h.$2]),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            const SectionHeader(title: 'Predicted race times'),
            AppCard(
              child: Column(
                children: [
                  for (final e in fitness.predictions.entries)
                    _Row(
                      raceLabels[e.key] ?? '',
                      Fmt.duration(e.value),
                      '${pace(e.value.inMilliseconds / 1000 / (e.key / 1000))}'
                      ' · Riegel ${Fmt.duration(Daniels.riegel(fitness.fromMeters, fitness.fromTime, e.key))}',
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xl),
            const SectionHeader(title: 'Training paces'),
            AppCard(
              child: Column(
                children: [
                  _Row(
                    'Easy',
                    '${Fmt.pace(fitness.paces.easy.$1, useMiles: useMiles)}–${pace(fitness.paces.easy.$2)}',
                    'Most of your running; you can talk',
                  ),
                  _Row(
                    'Marathon',
                    pace(fitness.paces.marathon),
                    'Steady, long efforts',
                  ),
                  _Row(
                    'Threshold',
                    pace(fitness.paces.threshold),
                    'Comfortably hard, about an hour at most',
                  ),
                  _Row(
                    'Interval',
                    pace(fitness.paces.interval),
                    'Hard reps of 3–5 minutes',
                  ),
                  _Row(
                    'Repetition',
                    pace(fitness.paces.repetition),
                    'Short, fast reps with full rest',
                  ),
                ],
              ),
            ),
          ],
          if (threshold != null) ...[
            const SizedBox(height: AppSpace.xl),
            const SectionHeader(title: 'Pace zones'),
            AppCard(
              child: Column(
                children: [
                  for (final (i, (fast, slow)) in PaceZones.bounds(
                    threshold,
                  ).indexed)
                    _Row(
                      'Z${i + 1}  ${PaceZones.names[i]}',
                      slow.isInfinite
                          ? 'slower than ${pace(fast)}'
                          : fast == 0
                          ? 'faster than ${pace(slow)}'
                          : '${Fmt.pace(fast, useMiles: useMiles)}–${pace(slow)}',
                      null,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, this.note);

  final String label;
  final String value;
  final String? note;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppText.bodyStrong),
                if (note != null)
                  Text(note!, style: AppText.caption.copyWith(fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Text(value, style: AppText.bodyStrong),
        ],
      ),
    );
  }
}

class _Sparkline extends CustomPainter {
  _Sparkline(this.values);
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    var lo = values.reduce((a, b) => a < b ? a : b);
    var hi = values.reduce((a, b) => a > b ? a : b);
    if (hi - lo < 1) {
      lo -= 0.5;
      hi += 0.5;
    }
    Offset at(int i) => Offset(
      size.width * i / (values.length - 1),
      size.height - 4 - (values[i] - lo) / (hi - lo) * (size.height - 8),
    );
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round
        ..color = AppColors.lime,
    );
    canvas.drawCircle(
      at(values.length - 1),
      4,
      Paint()..color = AppColors.lime,
    );
  }

  @override
  bool shouldRepaint(_Sparkline old) => old.values != values;
}
