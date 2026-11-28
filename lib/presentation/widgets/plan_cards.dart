import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/training_plan.dart';
import '../screens/plan_screen.dart';
import 'common.dart';

String sessionText(PlanSession s, {required bool useMiles}) =>
    s.kind == SessionKind.race
    ? s.title
    : '${s.title} · ${Fmt.distance(s.meters, useMiles: useMiles, decimals: 1)} '
          '${Fmt.unitLabelLower(useMiles: useMiles)}';

IconData statusIcon(DayStatus s) => switch (s) {
  DayStatus.done => Icons.check_circle_rounded,
  DayStatus.missed => Icons.remove_circle_outline_rounded,
  DayStatus.today => Icons.radio_button_checked_rounded,
  DayStatus.upcoming => Icons.radio_button_unchecked_rounded,
};

Color statusColor(DayStatus s) => switch (s) {
  DayStatus.done || DayStatus.today => AppColors.lime,
  _ => AppColors.textTertiary,
};

/// Progress tab: start a plan, or this week of the current one.
class PlanCard extends ConsumerWidget {
  const PlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planProvider).valueOrNull;
    final now = ref.watch(clockProvider)();
    final facts = ref.watch(factsProvider).valueOrNull ?? const [];
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    void open(Widget screen) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

    if (plan == null) {
      return AppCard(
        key: const Key('plan-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('TRAINING PLAN', style: AppText.label),
            const SizedBox(height: AppSpace.sm),
            Text('Plan for a 5K or 10K', style: AppText.bodyStrong),
            Text(
              'Runs laid out week by week up to race day.',
              style: AppText.caption,
            ),
            const SizedBox(height: AppSpace.md),
            GhostButton(
              key: const Key('plan-start'),
              label: 'Make a plan',
              icon: Icons.event_note_rounded,
              height: 44,
              onPressed: () => open(const PlanSetupScreen()),
            ),
          ],
        ),
      );
    }
    final today = DateTime(now.year, now.month, now.day);
    final weeksLeft = (plan.raceDate.difference(today).inDays / 7).ceil();
    final week = plan.weeks
        .where(
          (w) =>
              !w.monday.isAfter(today) &&
              w.monday.add(const Duration(days: 7)).isAfter(today),
        )
        .firstOrNull;
    return AppCard(
      key: const Key('plan-card'),
      onTap: () => open(const PlanScreen()),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '${plan.goal.label.toUpperCase()} PLAN',
                style: AppText.label,
              ),
              const Spacer(),
              Text(
                weeksLeft <= 0
                    ? 'Race week'
                    : '$weeksLeft ${weeksLeft == 1 ? 'week' : 'weeks'} to go',
                style: AppText.caption,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          for (final d in week?.days ?? const <PlanDay>[])
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Icon(
                    statusIcon(PlanStatus.of(d, facts, now: now)),
                    size: 16,
                    color: statusColor(PlanStatus.of(d, facts, now: now)),
                  ),
                  const SizedBox(width: AppSpace.sm),
                  SizedBox(
                    width: 40,
                    child: Text(
                      DateFormat('EEE').format(d.date),
                      style: AppText.caption,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      sessionText(d.session, useMiles: useMiles),
                      style: AppText.body,
                    ),
                  ),
                ],
              ),
            ),
          if (week == null)
            Text(
              'Race on ${DateFormat('EEE d MMM').format(plan.raceDate)}',
              style: AppText.caption,
            ),
        ],
      ),
    );
  }
}

/// Home: today's planned run, or the next one on a rest day.
class PlanTodayCard extends ConsumerWidget {
  const PlanTodayCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(planProvider).valueOrNull;
    if (plan == null) return const SizedBox.shrink();
    final now = ref.watch(clockProvider)();
    final facts = ref.watch(factsProvider).valueOrNull ?? const [];
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final today = DateTime(now.year, now.month, now.day);
    final day = plan.on(today);
    final next = plan.days.where((d) => d.date.isAfter(today)).firstOrNull;
    if (day == null && next == null) return const SizedBox.shrink();

    final String title;
    final String? detail;
    if (day != null) {
      final done = PlanStatus.of(day, facts, now: now) == DayStatus.done;
      title = 'Today: ${sessionText(day.session, useMiles: useMiles)}';
      detail = done ? 'Done — nice work' : '${plan.goal.label} plan';
    } else {
      title = 'Rest day';
      detail =
          'Next: ${DateFormat('EEE').format(next!.date)} · '
          '${sessionText(next.session, useMiles: useMiles)}';
    }
    return AppCard(
      key: const Key('plan-today'),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => const PlanScreen())),
      child: Row(
        children: [
          const Icon(Icons.event_note_rounded, color: AppColors.lime),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.bodyStrong),
                Text(detail, style: AppText.caption),
              ],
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
