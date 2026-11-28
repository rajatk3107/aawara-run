import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../screens/insights_screen.dart';
import 'common.dart';

/// Race labels for the predicted distances.
final raceLabels = <double, String>{
  5000.0: '5K',
  10000.0: '10K',
  21097.5: 'Half',
  42195.0: 'Marathon',
};

/// Predicted race times from recent efforts; opens Insights.
class PredictorCard extends ConsumerWidget {
  const PredictorCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fitness = ref.watch(fitnessProvider).valueOrNull;
    return AppCard(
      key: const Key('predictor-card'),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const InsightsScreen())),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('RACE PREDICTOR', style: AppText.label),
              const Spacer(),
              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.textTertiary,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          if (fitness == null)
            Text(
              'Run 3 km or more to see your predicted race times',
              style: AppText.caption,
            )
          else ...[
            Row(
              children: [
                for (final e in fitness.predictions.entries)
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(raceLabels[e.key] ?? '', style: AppText.caption),
                        const SizedBox(height: 2),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            Fmt.duration(e.value),
                            style: AppText.metric(size: 22),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              'From your ${raceLabels[fitness.fromMeters] ?? '${(fitness.fromMeters / 1000).toStringAsFixed(1)} km'}'
              ' on ${DateFormat('d MMM').format(fitness.fromDate)}',
              style: AppText.caption.copyWith(fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}
