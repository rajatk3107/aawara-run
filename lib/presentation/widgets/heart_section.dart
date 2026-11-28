import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/device/health_sync.dart';
import '../../domain/engines/heart_rate.dart';
import 'activity_charts.dart';
import 'common.dart';

const _heartColor = Color(0xFFE5534B);

/// Average and max heart rate, effort score, a chart and zones. Hidden
/// when the activity has no heart rate.
class HeartSection extends ConsumerWidget {
  const HeartSection({
    super.key,
    required this.activityId,
    required this.distanceMeters,
    required this.useMiles,
  });

  final String activityId;
  final double distanceMeters;
  final bool useMiles;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heartAsync = ref.watch(activityHeartProvider(activityId));
    final heart = heartAsync.valueOrNull;
    if (heart == null) {
      final track = ref.watch(activityTrackProvider(activityId)).valueOrNull;
      // Health Connect only shares about the last 30 days.
      final recent =
          track != null &&
          track.isNotEmpty &&
          DateTime.now().difference(track.first.timestamp) <
              healthHistoryWindow;
      return heartAsync.hasValue && recent
          ? _HealthFillButton(activityId: activityId)
          : const SizedBox.shrink();
    }
    final total = heart.zones.fold<int>(0, (s, d) => s + d.inMilliseconds);
    Widget stat(String label, String value, String unit, {Key? key}) =>
        Expanded(
          child: Column(
            key: key,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: AppText.label),
              const SizedBox(height: 2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: AppText.metric(size: 26)),
                  const SizedBox(width: 3),
                  Text(unit, style: AppText.caption),
                ],
              ),
            ],
          ),
        );
    return Padding(
      key: const Key('hr-section'),
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('HEART RATE', style: AppText.label),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              stat('Avg', '${heart.avg}', 'bpm'),
              stat('Max', '${heart.max}', 'bpm'),
              stat(
                'Effort',
                '${heart.effort.round()}',
                '',
                key: const Key('hr-effort'),
              ),
            ],
          ),
          if (heart.series.length >= 2) ...[
            const SizedBox(height: AppSpace.lg),
            AreaChart(
              points: heart.series,
              height: 150,
              color: _heartColor,
              averageValue: heart.avg.toDouble(),
              minRange: 20,
              totalDistanceMeters: distanceMeters,
              useMiles: useMiles,
              unitLabel: Fmt.unitLabelLower(useMiles: useMiles),
              yLabelBuilder: (v) => v.round().toString(),
            ),
          ],
          if (total > 0) ...[
            const SizedBox(height: AppSpace.lg),
            Column(
              key: const Key('hr-zones'),
              children: [
                for (var i = 4; i >= 0; i--)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 104,
                          child: Text(
                            'Z${i + 1} ${HeartZones.names[i]}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.caption,
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                            child: LinearProgressIndicator(
                              value: heart.zones[i].inMilliseconds / total,
                              minHeight: 10,
                              color: Color.lerp(
                                const Color(0xFF6CC28E),
                                _heartColor,
                                i / 4,
                              ),
                              backgroundColor: AppColors.surfaceHigh,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        SizedBox(
                          width: 84,
                          child: Text(
                            '${Fmt.duration(heart.zones[i])} · '
                            '${(heart.zones[i].inMilliseconds * 100 / total).round()}%',
                            textAlign: TextAlign.end,
                            style: AppText.caption,
                          ),
                        ),
                      ],
                    ),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Zones from a max heart rate of ${heart.zoneMax}',
                    style: AppText.caption.copyWith(fontSize: 10.5),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Offered on activities with a track but no heart rate: reads the heart
/// rate a watch or band saved to Health Connect for that time.
class _HealthFillButton extends ConsumerStatefulWidget {
  const _HealthFillButton({required this.activityId});

  final String activityId;

  @override
  ConsumerState<_HealthFillButton> createState() => _HealthFillButtonState();
}

class _HealthFillButtonState extends ConsumerState<_HealthFillButton> {
  bool _busy = false;

  Future<void> _fill() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final message = await fillHeartRateFromHealth(
      ref.read(healthSyncProvider),
      ref.read(activityRepositoryProvider),
      widget.activityId,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(activityHeartProvider(widget.activityId));
    ref.invalidate(heartProfileProvider);
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: GhostButton(
        key: const Key('hc-fill-hr'),
        label: _busy
            ? 'Looking in Health Connect…'
            : 'Get heart rate from Health Connect',
        icon: Icons.favorite_border_rounded,
        color: _heartColor,
        height: 46,
        onPressed: _busy ? null : _fill,
      ),
    );
  }
}
