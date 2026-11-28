import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/pace_zones.dart';

/// Time spent in each pace zone during one activity. Hidden until a
/// threshold pace is known.
class PaceZonesSection extends ConsumerWidget {
  const PaceZonesSection({super.key, required this.activityId});

  final String activityId;

  static const _colors = [
    Color(0xFF5B6B7F),
    Color(0xFF4F9DDE),
    Color(0xFF6CC28E),
    Color(0xFFC6F51E),
    Color(0xFFF2A93B),
    Color(0xFFE5534B),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final zones = ref.watch(activityZonesProvider(activityId)).valueOrNull;
    if (zones == null) return const SizedBox.shrink();
    final total = zones.fold<int>(0, (s, d) => s + d.inMilliseconds);
    if (total <= 0) return const SizedBox.shrink();
    return Padding(
      key: const Key('pace-zones'),
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PACE ZONES', style: AppText.label),
          const SizedBox(height: AppSpace.md),
          for (var i = zones.length - 1; i >= 0; i--)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 104,
                    child: Text(
                      'Z${i + 1} ${PaceZones.names[i]}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.caption,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      child: LinearProgressIndicator(
                        value: zones[i].inMilliseconds / total,
                        minHeight: 10,
                        color: _colors[i],
                        backgroundColor: AppColors.surfaceHigh,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  SizedBox(
                    width: 84,
                    child: Text(
                      '${Fmt.duration(zones[i])} · '
                      '${(zones[i].inMilliseconds * 100 / total).round()}%',
                      textAlign: TextAlign.end,
                      style: AppText.caption,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
