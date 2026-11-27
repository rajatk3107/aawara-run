import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/distances.dart';
import '../../domain/models/effort_entry.dart';
import '../../domain/models/share_data.dart';
import '../share/share_template.dart';
import '../app_shell.dart';
import '../app_tabs.dart';
import '../widgets/common.dart';
import 'activity_detail_screen.dart';
import 'share_activity_screen.dart';

const _gold = Color(0xFFE7B84A);
const _silver = Color(0xFFB8C0C8);
const _bronze = Color(0xFFC58A5A);

Color? _medal(int rank) => switch (rank) {
      1 => _gold,
      2 => _silver,
      3 => _bronze,
      _ => null,
    };

/// Every effort you've run at one distance: the podium, how your best has
/// improved over time, a year filter, and your top 10.
class BestEffortsScreen extends ConsumerStatefulWidget {
  const BestEffortsScreen({super.key, required this.initialMeters});

  final double initialMeters;

  @override
  ConsumerState<BestEffortsScreen> createState() => _BestEffortsScreenState();
}

class _BestEffortsScreenState extends ConsumerState<BestEffortsScreen> {
  late double _meters = widget.initialMeters;
  int? _year;

  @override
  Widget build(BuildContext context) {
    final label = Distances.labelFor(_meters);
    final efforts =
        ref.watch(effortsAtDistanceProvider(_meters)).valueOrNull;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.bg,
        appBar: AppBar(
          backgroundColor: AppColors.bg,
          title: Text('$label best efforts'),
          actions: [
            IconButton(
              key: const Key('share-pr'),
              tooltip: 'Share this record',
              icon: const Icon(Icons.ios_share_rounded),
              onPressed: efforts == null || efforts.isEmpty
                  ? null
                  : () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => ShareActivityScreen(
                          activityId: efforts.first.activityId,
                          initialTemplate: ShareTemplate.prMedal,
                          pr: SharePr(
                              label: label, seconds: efforts.first.seconds),
                        ),
                      )),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppColors.lime,
            labelColor: AppColors.lime,
            unselectedLabelColor: AppColors.textSecondary,
            tabs: [Tab(text: 'Analysis'), Tab(text: 'Top 10')],
          ),
        ),
        body: Column(
          children: [
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg, vertical: AppSpace.sm),
                children: [
                  for (final d in Distances.defaultPrDistances)
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpace.sm),
                      child: AppChip(
                        label: d.label,
                        selected: (d.meters - _meters).abs() < 0.5,
                        onTap: () => setState(() {
                          _meters = d.meters;
                          _year = null;
                        }),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: efforts == null
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.lime))
                  : efforts.isEmpty
                      ? _Empty(label: label)
                      : TabBarView(children: [
                          _analysis(efforts),
                          _top10(efforts),
                        ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _analysis(List<EffortEntry> all) {
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final years = {for (final e in all) e.startedAt.year}.toList()
      ..sort((a, b) => b.compareTo(a));
    final rankOf = {for (var i = 0; i < all.length; i++) all[i]: i + 1};
    final shown = _year == null
        ? (List.of(all)..sort((a, b) => b.startedAt.compareTo(a.startedAt)))
        : (all.where((e) => e.startedAt.year == _year).toList()
          ..sort((a, b) => b.startedAt.compareTo(a.startedAt)));

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              for (var i = 0; i < 3; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: i < 2 ? AppSpace.sm : 0),
                    child: i < all.length
                        ? _Podium(
                            key: Key('podium-${i + 1}'),
                            rank: i + 1,
                            effort: all[i],
                            meters: _meters,
                            useMiles: useMiles,
                          )
                        : const SizedBox.shrink(),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          Text('YOUR BEST OVER TIME', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          SizedBox(
            height: 140,
            child: CustomPaint(
              size: Size.infinite,
              painter: _ProgressionPainter(all),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              AppChip(
                label: 'All',
                selected: _year == null,
                onTap: () => setState(() => _year = null),
              ),
              for (final y in years)
                AppChip(
                  key: Key('year-$y'),
                  label: '$y',
                  selected: _year == y,
                  onTap: () => setState(() => _year = y),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          for (final e in shown)
            KeyedSubtree(
              key: ValueKey('a-${e.activityId}'),
              child: _EffortRow(
                key: const Key('effort-row'),
                effort: e,
                rank: rankOf[e]!,
                meters: _meters,
                useMiles: useMiles,
              ),
            ),
        ],
      ),
    );
  }

  Widget _top10(List<EffortEntry> all) {
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpace.lg),
      child: Column(
        children: [
          for (var i = 0; i < all.length && i < 10; i++)
            KeyedSubtree(
              key: ValueKey('t-${all[i].activityId}'),
              child: _EffortRow(
                key: const Key('top10-row'),
                effort: all[i],
                rank: i + 1,
                meters: _meters,
                useMiles: useMiles,
                showRankNumber: true,
              ),
            ),
        ],
      ),
    );
  }
}

class _Podium extends StatelessWidget {
  const _Podium({
    super.key,
    required this.rank,
    required this.effort,
    required this.meters,
    required this.useMiles,
  });

  final int rank;
  final EffortEntry effort;
  final double meters;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final color = _medal(rank)!;
    return AppCard(
      padding: const EdgeInsets.all(AppSpace.md),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ActivityDetailScreen(activityId: effort.activityId))),
      child: Column(
        children: [
          Icon(Icons.emoji_events_rounded, color: color, size: rank == 1 ? 30 : 24),
          const SizedBox(height: AppSpace.xs),
          FittedBox(
            child: Text(Fmt.duration(Duration(seconds: effort.seconds)),
                style: AppText.metric(size: rank == 1 ? 26 : 22, color: color)),
          ),
          Text(
            '${Fmt.pace(effort.seconds / (meters / 1000), useMiles: useMiles)}'
            ' /${Fmt.unitLabelLower(useMiles: useMiles)}',
            style: AppText.caption,
          ),
          Text(Fmt.shortDate(effort.startedAt),
              style: AppText.caption.copyWith(fontSize: 10.5)),
        ],
      ),
    );
  }
}

class _EffortRow extends StatelessWidget {
  const _EffortRow({
    super.key,
    required this.effort,
    required this.rank,
    required this.meters,
    required this.useMiles,
    this.showRankNumber = false,
  });

  final EffortEntry effort;
  final int rank;
  final double meters;
  final bool useMiles;
  final bool showRankNumber;

  @override
  Widget build(BuildContext context) {
    final medal = _medal(rank);
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ActivityDetailScreen(activityId: effort.activityId))),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
        child: Row(
          children: [
            SizedBox(
              width: 32,
              child: medal != null
                  ? Icon(Icons.emoji_events_rounded, color: medal, size: 20)
                  : Text(showRankNumber ? '$rank' : '',
                      style: AppText.bodyStrong
                          .copyWith(color: AppColors.textSecondary)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(effort.activityName,
                      style: AppText.bodyStrong,
                      overflow: TextOverflow.ellipsis),
                  Text(Fmt.shortDate(effort.startedAt), style: AppText.caption),
                ],
              ),
            ),
            Text(Fmt.duration(Duration(seconds: effort.seconds)),
                style: AppText.bodyStrong),
            const SizedBox(width: AppSpace.md),
            Text(
              '${Fmt.pace(effort.seconds / (meters / 1000), useMiles: useMiles)}'
              ' /${Fmt.unitLabelLower(useMiles: useMiles)}',
              style: AppText.caption,
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends ConsumerWidget {
  const _Empty({required this.label});

  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events_outlined,
                size: 48, color: AppColors.textTertiary),
            const SizedBox(height: AppSpace.lg),
            Text('No $label yet', style: AppText.title),
            const SizedBox(height: AppSpace.sm),
            Text('Run at least this far and your best time will show up here.',
                style: AppText.caption, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.xl),
            LimeButton(
              label: 'Record a run',
              expand: false,
              onPressed: () {
                ref.read(selectedTabProvider.notifier).state = AppTab.record;
                Navigator.of(context).popUntil((r) => r.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical position for a best time: faster sits higher, with 12 px of
/// margin. When the best never changed, the line sits mid-chart.
double progressionY(int seconds,
    {required double fast, required double slow, required double height}) {
  if ((slow - fast).abs() < 1) return height / 2;
  return 12 + (height - 24) * ((seconds - fast) / (slow - fast));
}

/// Best-so-far time across dates: a step line that only ever improves.
class _ProgressionPainter extends CustomPainter {
  _ProgressionPainter(this.efforts);

  final List<EffortEntry> efforts;

  @override
  void paint(Canvas canvas, Size size) {
    if (efforts.isEmpty) return;
    final byDate = List.of(efforts)
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final points = <(DateTime, int)>[];
    int? best;
    for (final e in byDate) {
      if (best == null || e.seconds < best) best = e.seconds;
      points.add((e.startedAt, best));
    }
    final t0 = points.first.$1.millisecondsSinceEpoch.toDouble();
    final t1 = points.last.$1.millisecondsSinceEpoch.toDouble();
    final slow = points.first.$2.toDouble();
    final fast = points.last.$2.toDouble();
    Offset at((DateTime, int) p) => Offset(
          t1 == t0
              ? size.width / 2
              : size.width * (p.$1.millisecondsSinceEpoch - t0) / (t1 - t0),
          progressionY(p.$2, fast: fast, slow: slow, height: size.height),
        );

    final grid = Paint()
      ..color = AppColors.hairline
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, size.height - 1),
        Offset(size.width, size.height - 1), grid);
    final line = Paint()
      ..color = AppColors.lime
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(at(points.first).dx, at(points.first).dy);
    for (var i = 1; i < points.length; i++) {
      final prev = at(points[i - 1]);
      final cur = at(points[i]);
      path
        ..lineTo(cur.dx, prev.dy)
        ..lineTo(cur.dx, cur.dy);
    }
    canvas.drawPath(path, line);
    canvas.drawCircle(at(points.last), 5, Paint()..color = _gold);
  }

  @override
  bool shouldRepaint(_ProgressionPainter old) => old.efforts != efforts;
}
