import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/gps_point.dart';
import '../widgets/common.dart';
import '../widgets/rebuild_progress.dart';
import '../widgets/route_map.dart';

/// Trim the start and/or end of a recorded activity, e.g. when you forgot
/// to stop recording. Records are rebuilt after saving.
class CropActivityScreen extends ConsumerStatefulWidget {
  const CropActivityScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<CropActivityScreen> createState() => _CropActivityScreenState();
}

class _CropActivityScreenState extends ConsumerState<CropActivityScreen> {
  List<TrackPoint>? _points;
  int _start = 0;
  int _end = 0;
  bool _saving = false;
  String? _error;

  /// Points per step button tap (~10 s at 1 Hz).
  static const _step = 10;

  @override
  void initState() {
    super.initState();
    ref.read(activityRepositoryProvider).trackPointsFor(widget.activityId).then(
      (pts) {
        if (!mounted) return;
        setState(() {
          _points = pts;
          _start = 0;
          _end = pts.isEmpty ? 0 : pts.length - 1;
        });
      },
    );
  }

  bool get _changed =>
      _points != null && (_start != 0 || _end != _points!.length - 1);

  void _move({int start = 0, int end = 0}) {
    final pts = _points!;
    setState(() {
      _error = null;
      _start = (_start + start).clamp(0, pts.length - 2);
      _end = (_end + end).clamp(_start + 1, pts.length - 1);
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    try {
      await ref
          .read(activityRepositoryProvider)
          .cropActivity(widget.activityId, startIndex: _start, endIndex: _end);
      await ref
          .read(segmentRepositoryProvider)
          .matchActivity(widget.activityId);
      ref.invalidate(activitySegmentsProvider(widget.activityId));
      final custom =
          ref.read(settingsProvider).valueOrNull?.customPrDistances ??
          const <double>[];
      if (!mounted) return;
      await withRebuildProgress(
        context,
        (onProgress) => ref
            .read(recordsServiceProvider)
            .rebuildAll(customDistances: custom, onProgress: onProgress),
      );
      ref.invalidate(activityProvider(widget.activityId));
      ref.invalidate(activityTrackProvider(widget.activityId));
      if (mounted) navigator.pop();
    } on ArgumentError {
      setState(() {
        _saving = false;
        _error = 'Keep at least 50 m of the activity.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final pts = _points;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Crop activity'),
      ),
      body: pts == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.lime),
            )
          : pts.length < 2
          ? const EmptyState(
              icon: Icons.content_cut_rounded,
              title: 'Nothing to crop',
              message: 'This activity has no GPS track.',
            )
          : _body(pts, useMiles),
    );
  }

  Widget _body(List<TrackPoint> pts, bool useMiles) {
    final first = pts[_start];
    final last = pts[_end];
    final kept = last.cumulativeMeters - first.cumulativeMeters;
    final keptTime = last.moving - first.moving;
    final t0 = pts.first.timestamp;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);

    return ListView(
      padding: const EdgeInsets.all(AppSpace.lg),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: RouteMap(
            points: pts.sublist(_start, _end + 1),
            height: 220,
            strokeWidth: 3,
            padding: 20,
          ),
        ),
        const SizedBox(height: AppSpace.lg),
        Text(
          '${Fmt.distance(kept, useMiles: useMiles)} $unit',
          key: const Key('crop-kept-distance'),
          style: AppText.metric(size: 40, color: AppColors.lime),
        ),
        Text('kept · ${Fmt.duration(keptTime)} moving', style: AppText.caption),
        const SizedBox(height: AppSpace.lg),
        RangeSlider(
          values: RangeValues(_start.toDouble(), _end.toDouble()),
          min: 0,
          max: (pts.length - 1).toDouble(),
          activeColor: AppColors.lime,
          onChanged: (v) => setState(() {
            _error = null;
            _start = v.start.round().clamp(0, pts.length - 2);
            _end = v.end.round().clamp(_start + 1, pts.length - 1);
          }),
        ),
        _StepRow(
          label: 'Start',
          value: '+${Fmt.duration(first.timestamp.difference(t0))}',
          lessKey: const Key('trim-start-less'),
          moreKey: const Key('trim-start-more'),
          onLess: () => _move(start: -_step),
          onMore: () => _move(start: _step),
        ),
        _StepRow(
          label: 'End',
          value: Fmt.duration(last.timestamp.difference(t0)),
          lessKey: const Key('trim-end-less'),
          moreKey: const Key('trim-end-more'),
          // "Less" keeps less (moves the end earlier).
          onLess: () => _move(end: _step),
          onMore: () => _move(end: -_step),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.md),
            child: Text(
              _error!,
              style: AppText.caption.copyWith(color: AppColors.danger),
            ),
          ),
        const SizedBox(height: AppSpace.xl),
        Text(
          'Cropping removes the trimmed part permanently and recalculates '
          'splits and records.',
          style: AppText.caption,
        ),
        const SizedBox(height: AppSpace.lg),
        LimeButton(
          key: const Key('save-crop'),
          label: 'Save crop',
          onPressed: _changed && !_saving ? _save : null,
        ),
      ],
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.value,
    required this.lessKey,
    required this.moreKey,
    required this.onLess,
    required this.onMore,
  });

  final String label;
  final String value;
  final Key lessKey;
  final Key moreKey;
  final VoidCallback onLess;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text(label, style: AppText.bodyStrong)),
          Expanded(child: Text(value, style: AppText.body)),
          IconButton(
            key: lessKey,
            tooltip: '$label: 10 s earlier',
            icon: const Icon(Icons.remove_circle_outline_rounded),
            onPressed: onLess,
          ),
          IconButton(
            key: moreKey,
            tooltip: '$label: 10 s later',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: onMore,
          ),
        ],
      ),
    );
  }
}
