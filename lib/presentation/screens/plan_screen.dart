import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/plan_generator.dart';
import '../../domain/models/training_plan.dart';
import '../widgets/common.dart';
import '../widgets/plan_cards.dart';

/// Every week of the plan with each day's status; move days or end it.
class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  Future<void> _end(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('End this plan?'),
        content: Text(
          'Your runs stay; only the plan goes.',
          style: AppText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            key: const Key('plan-end-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('End plan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(planRepositoryProvider).clear();
    ref.invalidate(planProvider);
    if (context.mounted) Navigator.of(context).maybePop();
  }

  Future<void> _move(
    BuildContext context,
    WidgetRef ref,
    TrainingPlan plan,
    PlanDay day,
  ) async {
    final to = await showDatePicker(
      context: context,
      initialDate: day.date,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: plan.raceDate,
      helpText: 'Move ${day.session.title.toLowerCase()} to',
    );
    if (to == null) return;
    await ref.read(planRepositoryProvider).save(plan.move(day.date, to));
    ref.invalidate(planProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planProvider).valueOrNull;
    final now = ref.watch(clockProvider)();
    final facts = ref.watch(factsProvider).valueOrNull ?? const [];
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text(plan == null ? 'Training plan' : '${plan.goal.label} plan'),
        actions: [
          if (plan != null)
            IconButton(
              key: const Key('plan-end'),
              tooltip: 'End plan',
              icon: const Icon(Icons.flag_outlined),
              onPressed: () => _end(context, ref),
            ),
        ],
      ),
      body: plan == null
          ? Center(child: Text('No plan yet', style: AppText.caption))
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.xxl,
              ),
              children: [
                Text(
                  'Race on ${DateFormat('EEEE d MMMM y').format(plan.raceDate)} · '
                  '${plan.runsPerWeek} runs a week',
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpace.lg),
                for (final (i, week) in plan.weeks.indexed) ...[
                  Text(
                    'Week ${i + 1} · '
                    '${Fmt.distance(week.totalMeters, useMiles: useMiles, decimals: 1)} $unit',
                    style: AppText.label,
                  ),
                  const SizedBox(height: AppSpace.sm),
                  AppCard(
                    padding: EdgeInsets.zero,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Column(
                        children: [
                          for (final d in week.days)
                            ListTile(
                              dense: true,
                              leading: Icon(
                                statusIcon(PlanStatus.of(d, facts, now: now)),
                                color: statusColor(
                                  PlanStatus.of(d, facts, now: now),
                                ),
                              ),
                              title: Text(
                                sessionText(d.session, useMiles: useMiles),
                              ),
                              subtitle: Text(
                                DateFormat('EEE d MMM').format(d.date),
                              ),
                              trailing: d.session.kind == SessionKind.race
                                  ? null
                                  : IconButton(
                                      key: Key(
                                        'plan-move-${DateFormat('yyyyMMdd').format(d.date)}',
                                      ),
                                      tooltip: 'Move',
                                      icon: const Icon(
                                        Icons.swap_horiz_rounded,
                                      ),
                                      onPressed: () =>
                                          _move(context, ref, plan, d),
                                    ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                ],
              ],
            ),
    );
  }
}

/// Goal, race date and runs a week, then the plan is laid out.
class PlanSetupScreen extends ConsumerStatefulWidget {
  const PlanSetupScreen({super.key});

  @override
  ConsumerState<PlanSetupScreen> createState() => _PlanSetupScreenState();
}

class _PlanSetupScreenState extends ConsumerState<PlanSetupScreen> {
  PlanGoal _goal = PlanGoal.fiveK;
  int _runs = 3;
  DateTime? _race;

  Future<void> _create() async {
    final now = ref.read(clockProvider)();
    final race = _race ?? now.add(const Duration(days: 70));
    final facts = await ref.read(factsProvider.future);
    final from = now.subtract(const Duration(days: 28));
    final recent =
        facts
            .where(
              (f) =>
                  f.sport.countsTowardRunRecords && f.startedAt.isAfter(from),
            )
            .fold<double>(0, (s, f) => s + f.distanceMeters) /
        4;
    final TrainingPlan plan;
    try {
      plan = PlanGenerator.generate(
        goal: _goal,
        raceDate: race,
        runsPerWeek: _runs,
        today: now,
        recentWeeklyMeters: recent,
      );
    } on PlanException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
      return;
    }
    await ref.read(planRepositoryProvider).save(plan);
    ref.invalidate(planProvider);
    if (mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const PlanScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final race = _race ?? now.add(const Duration(days: 70));
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('New plan'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpace.lg),
        children: [
          Text('GOAL', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              for (final g in PlanGoal.values)
                AppChip(
                  key: Key('plan-goal-${g.name}'),
                  label: g.label,
                  selected: _goal == g,
                  onTap: () => setState(() => _goal = g),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.xl),
          Text('RACE DAY', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          AppCard(
            key: const Key('plan-date'),
            onTap: () async {
              final picked = await showDatePicker(
                context: context,
                initialDate: race,
                firstDate: now.add(const Duration(days: 21)),
                lastDate: now.add(const Duration(days: 365)),
              );
              if (picked != null) setState(() => _race = picked);
            },
            child: Row(
              children: [
                const Icon(Icons.event_rounded, color: AppColors.lime),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Text(
                    DateFormat('EEEE d MMMM y').format(race),
                    style: AppText.bodyStrong,
                  ),
                ),
                Text('Change', style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.xl),
          Text('RUNS A WEEK', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              for (final n in const [3, 4])
                AppChip(
                  key: Key('plan-runs-$n'),
                  label: '$n runs',
                  selected: _runs == n,
                  onTap: () => setState(() => _runs = n),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            'One quality session (intervals or tempo), easy runs and a long '
            'run each week, growing steadily with a lighter week every '
            'fourth and an easy race week.',
            style: AppText.caption,
          ),
          const SizedBox(height: AppSpace.xl),
          LimeButton(
            key: const Key('plan-create'),
            label: 'CREATE PLAN',
            onPressed: _create,
          ),
        ],
      ),
    );
  }
}
