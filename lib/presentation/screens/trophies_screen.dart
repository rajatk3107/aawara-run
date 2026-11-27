import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/trophy_engine.dart';
import '../widgets/common.dart';

IconData trophyIcon(TrophyDef d) => switch (d.kind) {
  TrophyKind.first => Icons.flag_rounded,
  TrophyKind.distance => Icons.route_rounded,
  TrophyKind.count => Icons.emoji_events_rounded,
  TrophyKind.dayStreak ||
  TrophyKind.weekStreak => Icons.local_fire_department_rounded,
  TrophyKind.timeOfDay =>
    d.id == 'early-bird' ? Icons.wb_twilight_rounded : Icons.nightlight_round,
};

/// Earned trophies, this month's badges and what's next.
class TrophiesScreen extends ConsumerWidget {
  const TrophiesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trophies = ref.watch(trophyCaseProvider).valueOrNull;
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final date = DateFormat('d MMM y');

    String dist(double m) => Fmt.distance(m, useMiles: useMiles, decimals: 1);
    String unit() => Fmt.unitLabelLower(useMiles: useMiles);

    String progressText(TrophyStatus t) => switch (t.def.kind) {
      TrophyKind.first || TrophyKind.distance =>
        '${dist(t.current)} / ${dist(t.def.target)} ${unit()}',
      TrophyKind.count => '${t.current.round()} / ${t.def.target.round()}',
      TrophyKind.dayStreak =>
        '${t.current.round()} / ${t.def.target.round()} days',
      TrophyKind.weekStreak =>
        '${t.current.round()} / ${t.def.target.round()} weeks',
      TrophyKind.timeOfDay => 'Not yet',
    };

    String goalText(MonthlyGoal g) => g.title.contains('km')
        ? '${dist(g.current)} / ${dist(g.target)} ${unit()}'
        : g.title.contains('climb')
        ? '${g.current.round()} / ${g.target.round()} m'
        : '${g.current.round()} / ${g.target.round()}';

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Trophies'),
      ),
      body: trophies == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.lime),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.xxl,
              ),
              children: [
                Text(
                  '${trophies.earnedCount} of ${trophies.trophies.length} earned',
                  style: AppText.caption,
                ),
                const SizedBox(height: AppSpace.lg),
                const SectionHeader(title: 'This month'),
                AppCard(
                  child: Column(
                    children: [
                      for (final g in trophies.thisMonth)
                        _ProgressRow(
                          icon: Icons.calendar_month_rounded,
                          title: g.title,
                          detail: goalText(g),
                          progress: g.progress,
                          done: g.done,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpace.xl),
                const SectionHeader(title: 'Earned'),
                _EarnedGrid(
                  tiles: [
                    for (final t in [
                      ...trophies.trophies.where((t) => t.earned),
                    ]..sort((a, b) => b.earnedAt!.compareTo(a.earnedAt!)))
                      (
                        trophyIcon(t.def),
                        t.def.title,
                        date.format(t.earnedAt!),
                      ),
                  ],
                  empty: 'Your first activity earns your first trophy.',
                ),
                if (trophies.monthly.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.xl),
                  const SectionHeader(title: 'Monthly badges'),
                  _EarnedGrid(
                    tiles: [
                      for (final b in trophies.monthly)
                        (
                          Icons.calendar_month_rounded,
                          b.title,
                          '${b.month.year}',
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpace.xl),
                const SectionHeader(title: 'Next up'),
                AppCard(
                  child: Column(
                    children: [
                      for (final t in [
                        ...trophies.trophies.where((t) => !t.earned),
                      ]..sort((a, b) => b.progress.compareTo(a.progress)))
                        _ProgressRow(
                          icon: trophyIcon(t.def),
                          title: t.def.title,
                          subtitle: t.def.description,
                          detail: progressText(t),
                          progress: t.progress,
                        ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class _EarnedGrid extends StatelessWidget {
  const _EarnedGrid({required this.tiles, this.empty});

  final List<(IconData, String, String)> tiles;
  final String? empty;

  @override
  Widget build(BuildContext context) {
    if (tiles.isEmpty) {
      return Text(empty ?? '', style: AppText.caption);
    }
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpace.md,
      crossAxisSpacing: AppSpace.md,
      childAspectRatio: 0.78,
      children: [
        for (final (icon, title, caption) in tiles)
          Column(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.lime.withValues(alpha: 0.14),
                  border: Border.all(color: AppColors.lime, width: 2),
                ),
                child: Icon(icon, color: AppColors.lime, size: 26),
              ),
              const SizedBox(height: AppSpace.sm),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.bodyStrong.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.icon,
    required this.title,
    required this.detail,
    required this.progress,
    this.subtitle,
    this.done = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String detail;
  final double progress;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle_rounded : icon,
            size: 20,
            color: done ? AppColors.lime : AppColors.textSecondary,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodyStrong.copyWith(fontSize: 13),
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    Text(detail, style: AppText.caption),
                  ],
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: AppText.caption.copyWith(fontSize: 10.5),
                  ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    color: AppColors.lime,
                    backgroundColor: AppColors.surfaceHigh,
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
