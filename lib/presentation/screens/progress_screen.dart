import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/progress_engine.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/sport.dart';
import '../widgets/segments_section.dart';
import '../widgets/plan_cards.dart';
import '../widgets/predictor_card.dart';
import '../widgets/common.dart';
import '../widgets/goal_sheet.dart';
import '../widgets/progress_chart.dart';
import '../widgets/streak_calendar_sheet.dart';
import 'best_efforts_screen.dart';
import 'monthly_recap_screen.dart';
import 'training_log_screen.dart';
import '../../application/year_review_provider.dart';
import 'year_review_screen.dart';

const _rangeLabels = {
  ProgressRange.oneMonth: '1M',
  ProgressRange.threeMonths: '3M',
  ProgressRange.sixMonths: '6M',
  ProgressRange.yearToDate: 'YTD',
  ProgressRange.oneYear: '1Y',
};

const _metricLabels = {
  ProgressMetric.distance: 'Distance',
  ProgressMetric.time: 'Time',
  ProgressMetric.elevation: 'Elevation',
  ProgressMetric.count: 'Activities',
};

/// The Progress tab: this week, a weekly chart, streak, goals, the training
/// log and personal records.
class ProgressScreen extends ConsumerStatefulWidget {
  const ProgressScreen({super.key});

  @override
  ConsumerState<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends ConsumerState<ProgressScreen> {
  ProgressMetric _metric = ProgressMetric.distance;
  ProgressRange _range = ProgressRange.threeMonths;
  bool _compare = false;

  /// Null shows every sport together.
  SportType? _sport;

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(factsProvider).valueOrNull ?? const <ActivityFacts>[];
    final sports = {for (final f in all) f.sport}.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final sport = sports.contains(_sport) ? _sport : null;
    final facts = sport == null
        ? all
        : [
            for (final f in all)
              if (f.sport == sport) f,
          ];
    final now = ref.watch(clockProvider)();
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final goals = ref.watch(goalsProvider).valueOrNull ?? const [];
    final records = ref.watch(personalRecordsProvider).valueOrNull ?? const [];

    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.xxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('PROGRESS', style: AppText.sectionTitle),
            const SizedBox(height: 6),
            Text(
              'Your training',
              style: AppText.title.copyWith(fontSize: 26, letterSpacing: -0.8),
            ),
            const SizedBox(height: AppSpace.lg),
            if (sports.length > 1) ...[
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final sp in <SportType?>[null, ...sports])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpace.sm),
                        child: AppChip(
                          key: Key('progress-sport-${sp?.id ?? 'all'}'),
                          label: sp?.label ?? 'All sports',
                          selected: sp == sport,
                          onTap: () => setState(() => _sport = sp),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.lg),
            ],
            _thisWeek(facts, now, useMiles),
            const SizedBox(height: AppSpace.lg),
            _chartCard(facts, now, useMiles),
            const SizedBox(height: AppSpace.lg),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _streakCard(facts, now)),
                const SizedBox(width: AppSpace.md),
                Expanded(child: _logCard()),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            AppCard(
              key: const Key('recap-card'),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => MonthlyRecapScreen(sport: sport),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.auto_awesome_rounded,
                    color: AppColors.lime,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Monthly recap', style: AppText.bodyStrong),
                        Text(
                          'Your month as a story to share',
                          style: AppText.caption,
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textTertiary,
                  ),
                ],
              ),
            ),
            if (featuredReviewYear(now) case final year?
                when all.any((f) => f.startedAt.year == year)) ...[
              const SizedBox(height: AppSpace.md),
              AppCard(
                key: const Key('year-review-card'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => YearReviewScreen(year: year),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.celebration_rounded,
                      color: AppColors.lime,
                      size: 20,
                    ),
                    const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your $year in review',
                            style: AppText.bodyStrong,
                          ),
                          Text(
                            'The year as cards to share',
                            style: AppText.caption,
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textTertiary,
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpace.xl),
            SectionHeader(
              title: 'Goals',
              trailing: 'Add goal',
              onTrailingTap: () async {
                final goal = await showGoalSheet(context, useMiles: useMiles);
                if (goal != null) {
                  await ref.read(goalsProvider.notifier).add(goal);
                }
              },
            ),
            if (goals.isEmpty)
              Text(
                'Set a weekly, monthly or yearly target to work towards.',
                style: AppText.caption,
              )
            else
              for (var i = 0; i < goals.length; i++)
                KeyedSubtree(
                  key: ValueKey('goal-$i-${goals[i].hashCode}'),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: GoalCard(
                      key: const Key('goal-card'),
                      goal: goals[i],
                      progress: ProgressEngine.goalProgress(
                        goals[i],
                        all,
                        now: now,
                      ),
                      useMiles: useMiles,
                      onDelete: () =>
                          ref.read(goalsProvider.notifier).removeAt(i),
                    ),
                  ),
                ),
            const SizedBox(height: AppSpace.xl),
            const PredictorCard(),
            const SizedBox(height: AppSpace.md),
            const PlanCard(),
            const SizedBox(height: AppSpace.md),
            const SegmentsCard(),
            const SizedBox(height: AppSpace.xl),
            const SectionHeader(title: 'Personal records'),
            if (records.isEmpty)
              Text(
                'Finish a run and your fastest efforts will appear here.',
                style: AppText.caption,
              )
            else
              for (final r in records)
                KeyedSubtree(
                  key: ValueKey('record-${r.distanceMeters}'),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.md),
                    child: _RecordCard(
                      key: const Key('record-card'),
                      record: r,
                      useMiles: useMiles,
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _thisWeek(List<ActivityFacts> facts, DateTime now, bool useMiles) {
    double total(ProgressMetric m) => ProgressEngine.weekly(
      facts,
      m,
      ProgressRange.oneMonth,
      now: now,
    ).last.value;
    return AppCard(
      key: const Key('this-week'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('THIS WEEK', style: AppText.label),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: MetricBlock(
                  label: 'Distance',
                  value: Fmt.distance(
                    total(ProgressMetric.distance),
                    useMiles: useMiles,
                  ),
                  unit: Fmt.unitLabel(useMiles: useMiles),
                  valueSize: 30,
                ),
              ),
              Expanded(
                child: MetricBlock(
                  label: 'Time',
                  value: hoursMinutes(total(ProgressMetric.time)),
                  valueSize: 30,
                ),
              ),
              Expanded(
                child: MetricBlock(
                  label: 'Activities',
                  value: '${total(ProgressMetric.count).round()}',
                  valueSize: 30,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chartCard(List<ActivityFacts> facts, DateTime now, bool useMiles) {
    final current = ProgressEngine.weekly(facts, _metric, _range, now: now);
    final previous = _compare
        ? ProgressEngine.weekly(
            shiftWeeks(facts, current.length),
            _metric,
            _range,
            now: now,
          )
        : null;
    final (cur, prev) = ProgressEngine.compare(
      facts,
      _metric,
      _range,
      now: now,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final m in ProgressMetric.values)
                AppChip(
                  key: Key('metric-${m.name}'),
                  label: _metricLabels[m]!,
                  selected: m == _metric,
                  onTap: () => setState(() => _metric = m),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Text(
            compareSummary(_metric, cur, prev, useMiles: useMiles),
            key: const Key('chart-summary'),
            style: AppText.bodyStrong,
          ),
          const SizedBox(height: AppSpace.md),
          ProgressChart(
            key: const Key('progress-chart'),
            current: current,
            previous: previous,
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              for (final r in ProgressRange.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: AppChip(
                    key: Key('range-${_rangeLabels[r]}'),
                    label: _rangeLabels[r]!,
                    selected: r == _range,
                    onTap: () => setState(() => _range = r),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Expanded(
                child: Text('Compare to previous', style: AppText.caption),
              ),
              Switch(
                key: const Key('compare-toggle'),
                value: _compare,
                activeThumbColor: AppColors.lime,
                onChanged: (v) => setState(() => _compare = v),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _streakCard(List<ActivityFacts> facts, DateTime now) {
    final weeks = ProgressEngine.streakWeeks(facts, now: now);
    return AppCard(
      key: const Key('streak-card'),
      onTap: () => showStreakCalendar(context, facts: facts, now: now),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.local_fire_department_rounded,
            color: AppColors.lime,
            size: 20,
          ),
          const SizedBox(height: AppSpace.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              weeks == 1 ? '1 week' : '$weeks weeks',
              style: AppText.metric(size: 24),
            ),
          ),
          Text('Current streak', style: AppText.caption),
        ],
      ),
    );
  }

  Widget _logCard() {
    return AppCard(
      key: const Key('training-log-card'),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const TrainingLogScreen())),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.calendar_view_week_rounded,
            color: AppColors.lime,
            size: 20,
          ),
          const SizedBox(height: AppSpace.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text('Training log', style: AppText.metric(size: 24)),
          ),
          Text('Every week at a glance', style: AppText.caption),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({super.key, required this.record, required this.useMiles});

  final PersonalRecord record;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final improvement = record.improvementSeconds;
    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              BestEffortsScreen(initialMeters: record.distanceMeters),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppColors.limeWash,
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(color: AppColors.lime.withValues(alpha: 0.22)),
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    record.label,
                    style: AppText.metric(size: 17, color: AppColors.lime),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      Fmt.duration(Duration(seconds: record.bestSeconds)),
                      style: AppText.metric(size: 28),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${Fmt.pace(record.paceSecondsPerKm, useMiles: useMiles)}'
                      '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                      style: AppText.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  Fmt.dateWithYear(record.achievedAt),
                  style: AppText.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          if (improvement != null && improvement > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.lime.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                '-${improvement}s',
                style: AppText.label.copyWith(
                  fontSize: 9,
                  color: AppColors.lime,
                ),
              ),
            ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textTertiary,
          ),
        ],
      ),
    );
  }
}
