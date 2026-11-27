import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/goal.dart';
import '../../domain/models/sport.dart';
import 'common.dart';
import 'progress_chart.dart';

const _goalSports = [
  SportType.run,
  SportType.ride,
  SportType.walk,
  SportType.hike,
];

String _periodWord(GoalPeriod p) => switch (p) {
      GoalPeriod.week => 'Weekly',
      GoalPeriod.month => 'Monthly',
      GoalPeriod.year => 'Yearly',
    };

String _metricWord(GoalMetric m) => switch (m) {
      GoalMetric.distance => 'distance',
      GoalMetric.time => 'time',
      GoalMetric.runs => 'activities',
    };

/// "Weekly distance · Run".
String goalTitle(Goal g) =>
    '${_periodWord(g.period)} ${_metricWord(g.metric)}'
    '${g.sport == null ? '' : ' · ${g.sport!.label}'}';

String _trim(double v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

/// "5.0 / 20 km", "1h 10m / 5h 00m", "1 / 3 activities".
String goalProgressText(Goal g, GoalProgress p, {bool useMiles = false}) {
  switch (g.metric) {
    case GoalMetric.distance:
      final unit = useMiles ? Fmt.metersPerMile : 1000.0;
      return '${(p.done / unit).toStringAsFixed(1)} / ${_trim(g.target / unit)} '
          '${Fmt.unitLabelLower(useMiles: useMiles)}';
    case GoalMetric.time:
      return '${hoursMinutes(p.done)} / ${hoursMinutes(g.target)}';
    case GoalMetric.runs:
      return '${p.done.round()} / ${g.target.round()} activities';
  }
}

/// A goal with its progress bar for the current period.
class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.goal,
    required this.progress,
    this.useMiles = false,
    this.onTap,
    this.onDelete,
  });

  final Goal goal;
  final GoalProgress progress;
  final bool useMiles;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final done = progress.fraction >= 1;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(done ? Icons.check_circle_rounded : Icons.flag_rounded,
                  size: 16, color: AppColors.lime),
              const SizedBox(width: AppSpace.sm),
              Expanded(child: Text(goalTitle(goal), style: AppText.bodyStrong)),
              if (onDelete != null)
                GestureDetector(
                  key: const Key('goal-delete'),
                  onTap: onDelete,
                  child: const Icon(Icons.close_rounded,
                      size: 18, color: AppColors.textTertiary),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ProgressBar(value: progress.fraction),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Text(goalProgressText(goal, progress, useMiles: useMiles),
                  style: AppText.caption),
              const Spacer(),
              Text(Fmt.percent(progress.fraction), style: AppText.caption),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asks for a new goal. Returns null when dismissed.
Future<Goal?> showGoalSheet(BuildContext context, {bool useMiles = false}) {
  return showModalBottomSheet<Goal>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    builder: (_) => _GoalSheet(useMiles: useMiles),
  );
}

class _GoalSheet extends StatefulWidget {
  const _GoalSheet({required this.useMiles});

  final bool useMiles;

  @override
  State<_GoalSheet> createState() => _GoalSheetState();
}

class _GoalSheetState extends State<_GoalSheet> {
  GoalPeriod _period = GoalPeriod.week;
  GoalMetric _metric = GoalMetric.distance;
  SportType? _sport;
  final _target = TextEditingController();

  @override
  void dispose() {
    _target.dispose();
    super.dispose();
  }

  String get _unit => switch (_metric) {
        GoalMetric.distance => Fmt.unitLabelLower(useMiles: widget.useMiles),
        GoalMetric.time => 'hours',
        GoalMetric.runs => 'activities',
      };

  double? get _parsed {
    final v = double.tryParse(_target.text.trim().replaceAll(',', '.'));
    if (v == null || v <= 0 || v > 100000) return null;
    return v;
  }

  Goal? get _goal {
    final v = _parsed;
    if (v == null) return null;
    final target = switch (_metric) {
      GoalMetric.distance =>
        v * (widget.useMiles ? Fmt.metersPerMile : 1000.0),
      GoalMetric.time => v * 3600,
      GoalMetric.runs => v.roundToDouble(),
    };
    if (target <= 0) return null;
    return Goal(period: _period, metric: _metric, target: target, sport: _sport);
  }

  Widget _chips<T>(List<T> values, T selected, String Function(T) label,
          String Function(T) key, void Function(T) pick) =>
      Wrap(
        spacing: AppSpace.sm,
        runSpacing: AppSpace.sm,
        children: [
          for (final v in values)
            AppChip(
              key: Key(key(v)),
              label: label(v),
              selected: v == selected,
              onTap: () => setState(() => pick(v)),
            ),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final goal = _goal;
    return Padding(
      padding: EdgeInsets.fromLTRB(AppSpace.lg, AppSpace.lg, AppSpace.lg,
          AppSpace.lg + MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('New goal', style: AppText.title),
            const SizedBox(height: AppSpace.lg),
            Text('PERIOD', style: AppText.label),
            const SizedBox(height: AppSpace.sm),
            _chips<GoalPeriod>(GoalPeriod.values, _period, _periodWord,
                (p) => 'goal-period-${p.name}', (p) => _period = p),
            const SizedBox(height: AppSpace.lg),
            Text('MEASURE', style: AppText.label),
            const SizedBox(height: AppSpace.sm),
            _chips<GoalMetric>(
                GoalMetric.values,
                _metric,
                (m) => switch (m) {
                      GoalMetric.distance => 'Distance',
                      GoalMetric.time => 'Time',
                      GoalMetric.runs => 'Activities',
                    },
                (m) => 'goal-metric-${m.name}',
                (m) => _metric = m),
            const SizedBox(height: AppSpace.lg),
            Text('TARGET', style: AppText.label),
            const SizedBox(height: AppSpace.sm),
            TextField(
              key: const Key('goal-target'),
              controller: _target,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: AppText.bodyStrong,
              decoration: InputDecoration(suffixText: _unit, hintText: '0'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpace.lg),
            Text('SPORT', style: AppText.label),
            const SizedBox(height: AppSpace.sm),
            _chips<SportType?>(
                [null, ..._goalSports],
                _sport,
                (s) => s?.label ?? 'All sports',
                (s) => 'goal-sport-${s?.id ?? 'all'}',
                (s) => _sport = s),
            const SizedBox(height: AppSpace.xl),
            LimeButton(
              key: const Key('goal-save'),
              label: 'Save goal',
              onPressed:
                  goal == null ? null : () => Navigator.of(context).pop(goal),
            ),
          ],
        ),
      ),
    );
  }
}
