import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../application/year_review_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/year_in_review.dart';
import '../widgets/route_map.dart';
import 'share_card.dart' show shareCardSize;

String _hours(Duration d) {
  final h = d.inHours, m = d.inMinutes % 60;
  return h == 0 ? '${m}m' : '${h}h ${m}m';
}

String _clock(int seconds) {
  final h = seconds ~/ 3600, m = seconds % 3600 ~/ 60, s = seconds % 60;
  String two(int v) => v.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

const _gradient = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1B2210), AppColors.bg, AppColors.bg],
  ),
);

Widget _brandRow(String right) => Row(
  children: [
    Flexible(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          'AAWARA RUN',
          style: AppText.metric(
            size: 15,
            color: AppColors.lime,
          ).copyWith(letterSpacing: 3.5),
        ),
      ),
    ),
    const Spacer(),
    Text(right, style: AppText.label.copyWith(letterSpacing: 2)),
  ],
);

/// The year's totals and its months, at 360×640.
class YearTotalsCard extends StatelessWidget {
  const YearTotalsCard({super.key, required this.stats, this.useMiles = false});

  final YearStats stats;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    Widget figure(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label.copyWith(letterSpacing: 1.6)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: AppText.metric(size: 26)),
          ),
        ],
      ),
    );
    return SizedBox.fromSize(
      key: const Key('year-card-totals'),
      size: shareCardSize,
      child: DecoratedBox(
        decoration: _gradient,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 34, 28, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _brandRow('YEAR IN REVIEW'),
              const SizedBox(height: 26),
              Text('${stats.year}', style: AppText.metric(size: 64)),
              const Spacer(),
              Text('DISTANCE', style: AppText.label.copyWith(letterSpacing: 2)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Fmt.distance(
                        stats.distanceMeters,
                        useMiles: useMiles,
                        decimals: 1,
                      ),
                      style: AppText.metric(size: 88),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      unit,
                      style: AppText.label.copyWith(
                        fontSize: 20,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  figure('ACTIVITIES', '${stats.count}'),
                  figure('TIME', _hours(stats.moving)),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  figure('CLIMB', '${Fmt.elevation(stats.elevationGain)} m'),
                  figure('ACTIVE DAYS', '${stats.activeDays}'),
                ],
              ),
              const SizedBox(height: 24),
              _MonthBars(perMonth: stats.perMonthMeters),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthBars extends StatelessWidget {
  const _MonthBars({required this.perMonth});

  final List<double> perMonth;

  @override
  Widget build(BuildContext context) {
    final most = perMonth.fold<double>(0, math.max);
    const letters = 'JFMAMJJASOND';
    return SizedBox(
      height: 92,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var m = 0; m < 12; m++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2.5),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      height: most <= 0
                          ? 3
                          : math.max(3, 70 * perMonth[m] / most),
                      decoration: BoxDecoration(
                        color: perMonth[m] > 0 && perMonth[m] == most
                            ? AppColors.lime
                            : AppColors.lime.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(letters[m], style: AppText.label),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Best month, longest activity, PRs, trophies and places, at 360×640.
class YearHighlightsCard extends StatelessWidget {
  const YearHighlightsCard({
    super.key,
    required this.review,
    this.useMiles = false,
  });

  final YearReview review;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final s = review.stats;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    String dist(double m) =>
        '${Fmt.distance(m, useMiles: useMiles, decimals: 1)} $unit';
    Widget block(String label, Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppText.label.copyWith(letterSpacing: 2)),
          const SizedBox(height: 3),
          child,
        ],
      ),
    );
    Text line(String text, {double size = 15, Color? color}) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: AppText.bodyStrong.copyWith(fontSize: size, color: color),
    );

    return SizedBox.fromSize(
      key: const Key('year-card-highlights'),
      size: shareCardSize,
      child: DecoratedBox(
        decoration: _gradient,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 34, 28, 26),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _brandRow('${s.year} HIGHLIGHTS'),
              const SizedBox(height: 22),
              if (s.bestMonth case (final month, final meters))
                block(
                  'BEST MONTH',
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        DateFormat('MMMM').format(month).toUpperCase(),
                        style: AppText.metric(size: 28),
                      ),
                      const SizedBox(width: 10),
                      Text(dist(meters), style: AppText.caption),
                    ],
                  ),
                ),
              if (s.longest case (_, final meters))
                block(
                  'LONGEST',
                  line('${review.longestName ?? 'Activity'} · ${dist(meters)}'),
                ),
              block(
                'PRS SET',
                s.prs.isEmpty
                    ? line('—', color: AppColors.textSecondary)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final (_, label, secs) in s.prs.take(3))
                            line('$label · ${_clock(secs)}', size: 14),
                          if (s.prs.length > 3)
                            Text(
                              '+${s.prs.length - 3} more',
                              style: AppText.caption,
                            ),
                        ],
                      ),
              ),
              block(
                'TROPHIES',
                line(
                  s.trophies.isEmpty
                      ? '—'
                      : '${s.trophies.length} · '
                            '${s.trophies.take(2).map((t) => t.$2).join(', ')}',
                  size: 14,
                ),
              ),
              if (s.places.isNotEmpty) ...[
                Text(
                  'FAVOURITE PLACES',
                  style: AppText.label.copyWith(letterSpacing: 2),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final p in s.places)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: RouteMap(
                                    points:
                                        review.placeTracks[p
                                            .latestActivityId] ??
                                        const [],
                                    height: double.infinity,
                                    strokeWidth: 2,
                                    padding: 8,
                                    borderRadius: AppRadius.sm,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${p.count} ${p.count == 1 ? 'start' : 'starts'}',
                                  style: AppText.caption,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ] else
                const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
