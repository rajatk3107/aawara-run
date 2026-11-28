import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/gps_point.dart';
import '../widgets/common.dart';
import '../widgets/route_map.dart';

/// Pick a stretch of this run to time on every run that covers it.
class CreateSegmentScreen extends ConsumerStatefulWidget {
  const CreateSegmentScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<CreateSegmentScreen> createState() =>
      _CreateSegmentScreenState();
}

class _CreateSegmentScreenState extends ConsumerState<CreateSegmentScreen> {
  final _name = TextEditingController();
  List<TrackPoint>? _points;
  int _start = 0;
  int _end = 0;
  bool _saving = false;
  String? _error;
  static const _step = 10;

  @override
  void initState() {
    super.initState();
    ref.read(activityRepositoryProvider).trackPointsFor(widget.activityId).then(
      (pts) {
        if (!mounted) return;
        setState(() {
          _points = pts;
          _end = pts.isEmpty ? 0 : pts.length - 1;
        });
      },
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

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
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final repo = ref.read(segmentRepositoryProvider);
    try {
      final segment = await repo.create(
        name: _name.text,
        activityId: widget.activityId,
        startIndex: _start,
        endIndex: _end,
      );
      final found = await repo.matchAll(segment);
      ref.invalidate(segmentsProvider);
      ref.invalidate(activitySegmentsProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Segment saved · on $found ${found == 1 ? 'run' : 'runs'}',
          ),
        ),
      );
      if (mounted) navigator.pop();
    } on ArgumentError {
      setState(() {
        _saving = false;
        _error = 'A segment needs at least 100 m.';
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
        title: const Text('New segment'),
      ),
      body: pts == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.lime),
            )
          : pts.length < 2
          ? const EmptyState(
              icon: Icons.timeline_rounded,
              title: 'No route',
              message: 'This activity has no GPS track.',
            )
          : _body(pts, useMiles),
    );
  }

  Widget _body(List<TrackPoint> pts, bool useMiles) {
    final first = pts[_start], last = pts[_end];
    final meters = last.cumulativeMeters - first.cumulativeMeters;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    Widget stepper(
      String label,
      String key,
      int value,
      void Function(int) on,
    ) => Row(
      children: [
        Expanded(child: Text(label, style: AppText.bodyStrong)),
        IconButton(
          key: Key('$key-minus'),
          icon: const Icon(Icons.remove_rounded),
          onPressed: () => on(-_step),
        ),
        IconButton(
          key: Key('$key-plus'),
          icon: const Icon(Icons.add_rounded),
          onPressed: () => on(_step),
        ),
      ],
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.lg,
        AppSpace.xxl * 2,
      ),
      children: [
        Stack(
          children: [
            RouteMap(points: pts, height: 220, color: AppColors.textTertiary),
            RouteMap(
              points: pts.sublist(_start, _end + 1),
              height: 220,
              background: Colors.transparent,
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        Text(
          '${Fmt.distance(meters, useMiles: useMiles)} $unit selected',
          style: AppText.title.copyWith(fontSize: 22),
        ),
        if (_error != null)
          Text(
            _error!,
            style: AppText.caption.copyWith(color: AppColors.danger),
          ),
        const SizedBox(height: AppSpace.md),
        stepper('Start', 'segment-start', _start, (d) => _move(start: d)),
        stepper('End', 'segment-end', _end, (d) => _move(end: d)),
        RangeSlider(
          key: const Key('segment-range'),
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
        const SizedBox(height: AppSpace.md),
        TextField(
          key: const Key('segment-name'),
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(labelText: 'Segment name'),
        ),
        const SizedBox(height: AppSpace.xl),
        LimeButton(
          key: const Key('segment-save'),
          label: _saving ? 'SAVING…' : 'SAVE SEGMENT',
          onPressed: _saving ? null : _save,
        ),
      ],
    );
  }
}
