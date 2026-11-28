import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/stats_engine.dart';
import '../../domain/models/sport.dart';
import '../widgets/common.dart';
import '../widgets/progress_chart.dart' show hoursMinutes;
import '../../domain/engines/year_in_review.dart';
import 'year_review_screen.dart';

/// Last 4 weeks, this year and all time, for every sport or one.
class StatisticsScreen extends ConsumerStatefulWidget {
  const StatisticsScreen({super.key});

  @override
  ConsumerState<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends ConsumerState<StatisticsScreen> {
  SportType? _sport;

  @override
  Widget build(BuildContext context) {
    final facts = ref.watch(factsProvider).valueOrNull ?? const [];
    final now = ref.watch(clockProvider)();
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final sports = {for (final f in facts) f.sport}.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final s = StatsEngine.compute(facts, now: now, sport: _sport);

    String dist(double m) =>
        '${Fmt.distance(m, useMiles: useMiles, decimals: 1)} '
        '${Fmt.unitLabelLower(useMiles: useMiles)}';
    String time(Duration d) => hoursMinutes(d.inSeconds.toDouble());
    String climb(double m) => '${m.round()} m';
    final recent = s.last4Weeks;
    final all = s.allTime;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Statistics'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xxl,
        ),
        children: [
          if (sports.length > 1) ...[
            Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: [
                for (final sp in [null, ...sports])
                  AppChip(
                    key: Key('stats-sport-${sp?.id ?? 'all'}'),
                    label: sp?.label ?? 'All',
                    selected: _sport == sp,
                    onTap: () => setState(() => _sport = sp),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
          ],
          const SectionHeader(title: 'Last 4 weeks'),
          _Card(
            rows: [
              ('Activities / week', (recent.count / 4).toStringAsFixed(1)),
              ('Distance / week', dist(recent.meters / 4)),
              ('Time / week', time(recent.moving ~/ 4)),
              ('Elevation / week', climb(recent.climb / 4)),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          const SectionHeader(title: 'This year'),
          _Card(
            rows: [
              ('Activities', '${s.thisYear.count}'),
              ('Distance', dist(s.thisYear.meters)),
              ('Time', time(s.thisYear.moving)),
              ('Elevation gain', climb(s.thisYear.climb)),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          const SectionHeader(title: 'Year in review'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  for (final year in YearInReview.years(facts))
                    ListTile(
                      key: Key('year-review-$year'),
                      title: Text('$year', style: AppText.bodyStrong),
                      trailing: const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textTertiary,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => YearReviewScreen(year: year),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          const SectionHeader(title: 'All time'),
          _Card(
            rows: [
              ('Activities', '${all.totals.count}'),
              ('Distance', dist(all.totals.meters)),
              ('Time', time(all.totals.moving)),
              ('Elevation gain', climb(all.totals.climb)),
              ('Longest', dist(all.longestMeters)),
              ('Biggest climb', climb(all.biggestClimb)),
              (
                'Best week',
                all.bestWeek == null
                    ? '—'
                    : '${dist(all.bestWeekMeters)} · '
                          'w/c ${DateFormat('d MMM').format(all.bestWeek!)}',
              ),
              (
                'Best month',
                all.bestMonth == null
                    ? '—'
                    : '${dist(all.bestMonthMeters)} · '
                          '${DateFormat('MMM y').format(all.bestMonth!)}',
              ),
              (
                'Longest streak',
                '${all.longestDayStreak} '
                    '${all.longestDayStreak == 1 ? 'day' : 'days'}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.sm,
      ),
      child: Column(
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Row(
                children: [
                  Expanded(child: Text(label, style: AppText.body)),
                  Flexible(
                    child: Text(
                      value,
                      textAlign: TextAlign.end,
                      style: AppText.bodyStrong,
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
