import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../screens/activity_detail_screen.dart';
import 'common.dart';

/// "Same route" comparison on an activity: how this run compares with every
/// other time you ran the same route. Hidden until there is a repeat.
class SameRouteSection extends ConsumerWidget {
  const SameRouteSection({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches =
        ref.watch(matchedActivitiesProvider(activityId)).valueOrNull ?? const [];
    if (matches.length < 2) return const SizedBox.shrink();

    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    final paced = matches.where((m) => m.paceSecondsPerKm > 0).toList();
    final fastest = paced.isEmpty
        ? null
        : paced.reduce((a, b) => a.paceSecondsPerKm <= b.paceSecondsPerKm ? a : b);
    final average = paced.isEmpty
        ? 0.0
        : paced.map((m) => m.paceSecondsPerKm).reduce((a, b) => a + b) /
            paced.length;
    final me = matches.firstWhere((m) => m.activityId == activityId,
        orElse: () => matches.last);
    String pace(double s) => '${Fmt.pace(s, useMiles: useMiles)} /$unit';

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Same route · ${matches.length} runs', style: AppText.title),
          const SizedBox(height: AppSpace.md),
          Row(children: [
            Expanded(
              child: MetricBlock(
                key: const Key('same-route-this'),
                label: 'This run',
                value: pace(me.paceSecondsPerKm),
                valueSize: 24,
                valueColor: AppColors.lime,
              ),
            ),
            if (fastest != null)
              Expanded(
                child: MetricBlock(
                  label: 'Fastest',
                  value: pace(fastest.paceSecondsPerKm),
                  valueSize: 24,
                  valueColor: AppColors.warning,
                ),
              ),
            Expanded(
              child: MetricBlock(
                label: 'Average',
                value: pace(average),
                valueSize: 24,
              ),
            ),
          ]),
          const SizedBox(height: AppSpace.md),
          SizedBox(
            height: 56,
            child: CustomPaint(
              size: Size.infinite,
              painter: _PaceTrendPainter(
                paces: [for (final m in matches) m.paceSecondsPerKm],
                current: matches.indexOf(me),
                fastest: fastest == null ? -1 : matches.indexOf(fastest),
              ),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          for (final m in matches.reversed)
            InkWell(
              onTap: m.activityId == activityId
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) =>
                          ActivityDetailScreen(activityId: m.activityId))),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Row(children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(m.name,
                            style: AppText.bodyStrong.copyWith(
                                color: m.activityId == activityId
                                    ? AppColors.lime
                                    : AppColors.textPrimary)),
                        Text(Fmt.shortDate(m.startedAt), style: AppText.caption),
                      ],
                    ),
                  ),
                  Text(pace(m.paceSecondsPerKm), style: AppText.body),
                  const SizedBox(width: AppSpace.md),
                  Text(Fmt.duration(m.moving), style: AppText.caption),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

/// One dot per run, oldest left; higher means faster.
class _PaceTrendPainter extends CustomPainter {
  _PaceTrendPainter({
    required this.paces,
    required this.current,
    required this.fastest,
  });

  final List<double> paces;
  final int current;
  final int fastest;

  @override
  void paint(Canvas canvas, Size size) {
    final valid = paces.where((p) => p > 0).toList();
    if (valid.length < 2) return;
    final lo = valid.reduce((a, b) => a < b ? a : b);
    final hi = valid.reduce((a, b) => a > b ? a : b);
    final span = (hi - lo).abs() < 1 ? 1.0 : hi - lo;
    Offset at(int i) => Offset(
          paces.length == 1 ? size.width / 2 : size.width * i / (paces.length - 1),
          // Faster (smaller) paces sit higher.
          8 + (size.height - 16) * ((paces[i] - lo) / span),
        );

    final line = Paint()
      ..color = AppColors.textTertiary
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < paces.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(path, line);
    for (var i = 0; i < paces.length; i++) {
      final color = i == fastest
          ? AppColors.warning
          : i == current
              ? AppColors.lime
              : AppColors.textSecondary;
      canvas.drawCircle(at(i), i == current ? 5 : 3.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(_PaceTrendPainter old) =>
      old.paces != paces || old.current != current || old.fastest != fastest;
}
