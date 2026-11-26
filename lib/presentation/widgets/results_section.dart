import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart';

/// Results section: best efforts with rank icons and captions.
class ResultsSection extends StatelessWidget {
  const ResultsSection({
    super.key,
    required this.efforts,
    required this.useMiles,
  });

  final List<BestEffort> efforts;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final achievements = efforts.where((e) => e.rank != null).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Results', style: AppText.title.copyWith(fontSize: 20)),
        const SizedBox(height: AppSpace.lg),

        Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  Text('Best Efforts', style: AppText.caption.copyWith(fontSize: 11)),
                  const SizedBox(height: 3),
                  Text(
                    '${efforts.length}',
                    style: AppText.metric(size: 22),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text('Achievements', style: AppText.caption.copyWith(fontSize: 11)),
                  const SizedBox(height: 3),
                  Text(
                    '$achievements',
                    style: AppText.metric(size: 22),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: AppSpace.lg),

        for (final e in efforts)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.lg),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 34,
                  child: Icon(
                    e.isPersonalRecord
                        ? Icons.emoji_events_rounded
                        : e.rank != null
                            ? Icons.military_tech_rounded
                            : Icons.directions_run_rounded,
                    size: 22,
                    color: e.isPersonalRecord
                        ? AppColors.lime
                        : AppColors.textTertiary,
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.label,
                        style: AppText.bodyStrong.copyWith(fontSize: 13.5),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            Fmt.duration(Duration(seconds: e.seconds)),
                            style: AppText.body.copyWith(fontSize: 12.5),
                          ),
                          const SizedBox(width: AppSpace.md),
                          Text(
                            Fmt.pace(e.paceSecondsPerKm, useMiles: useMiles),
                            style: AppText.body.copyWith(fontSize: 12.5),
                          ),
                          Text(
                            '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                            style: AppText.label.copyWith(fontSize: 8.5),
                          ),
                        ],
                      ),
                      if (e.caption.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          e.caption,
                          style: AppText.caption.copyWith(
                            fontSize: 10.5,
                            color: e.isPersonalRecord
                                ? AppColors.lime
                                : AppColors.textTertiary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

