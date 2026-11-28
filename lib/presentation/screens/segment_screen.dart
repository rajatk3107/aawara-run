import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/route_privacy.dart';
import '../../domain/models/gps_point.dart';
import '../widgets/route_map_view.dart';
import 'activity_detail_screen.dart';

/// Track points for drawing a plain line on the route map.
List<TrackPoint> _asTrack(List<RoutePoint> pts) {
  final t0 = DateTime(2000);
  return [
    for (final (i, (lat, lon)) in pts.indexed)
      TrackPoint(
        point: GpsPoint(
          lat: lat,
          lon: lon,
          timestamp: t0.add(Duration(seconds: i)),
        ),
        cumulativeMeters: 0,
        elapsed: Duration(seconds: i),
        moving: Duration(seconds: i),
      ),
  ];
}

/// One segment: its line on the map and every time on it, fastest first.
class SegmentScreen extends ConsumerWidget {
  const SegmentScreen({super.key, required this.segmentId});

  final String segmentId;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete this segment?'),
        content: Text(
          'Your runs stay; only the segment and its times go.',
          style: AppText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            key: const Key('segment-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(segmentRepositoryProvider).delete(segmentId);
    ref.invalidate(segmentsProvider);
    ref.invalidate(activitySegmentsProvider);
    if (context.mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final efforts =
        ref.watch(segmentEffortsProvider(segmentId)).valueOrNull ?? const [];
    final segment = efforts.isEmpty ? null : efforts.first.segment;
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final (source, offline) = ref.watch(mapAppearanceProvider);
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(segment?.name ?? 'Segment'),
        actions: [
          IconButton(
            key: const Key('segment-delete'),
            tooltip: 'Delete segment',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => _delete(context, ref),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xxl,
        ),
        children: [
          if (segment != null) ...[
            RouteMapView(
              points: _asTrack(segment.points),
              height: 200,
              source: source,
              offline: offline,
              interactive: false,
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              '${segment.name} · ${Fmt.distance(segment.meters, useMiles: useMiles)} $unit · '
              '${efforts.length} ${efforts.length == 1 ? 'run' : 'runs'}',
              style: AppText.caption,
            ),
            const SizedBox(height: AppSpace.lg),
          ] else
            Text('No times on this segment yet.', style: AppText.caption),
          for (final e in efforts)
            InkWell(
              key: Key('segment-effort-${e.rank}'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      ActivityDetailScreen(activityId: e.activityId),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Row(
                  children: [
                    SizedBox(
                      width: 32,
                      child: e.isBest
                          ? const Icon(
                              Icons.emoji_events_rounded,
                              color: AppColors.lime,
                              size: 20,
                            )
                          : Text(
                              '${e.rank}',
                              style: AppText.metric(
                                size: 16,
                                color: AppColors.textTertiary,
                              ),
                            ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.activityName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.bodyStrong,
                          ),
                          Text(
                            DateFormat('d MMM y').format(e.start),
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          Fmt.duration(e.elapsed),
                          style: AppText.metric(size: 18),
                        ),
                        Text(
                          '${Fmt.pace(e.paceSecondsPerKm, useMiles: useMiles)} /$unit',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
