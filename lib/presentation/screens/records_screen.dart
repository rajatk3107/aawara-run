import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/distances.dart';
import '../widgets/common.dart';
import 'activity_detail_screen.dart';

/// Personal record dashboard: every configured distance and its best time.
class RecordsScreen extends ConsumerWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(personalRecordsProvider);
    final settings = ref.watch(settingsProvider).valueOrNull;
    final useMiles = settings?.useMiles ?? false;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('PERSONAL RECORDS', style: AppText.sectionTitle),
                  const SizedBox(height: 6),
                  Text(
                    'Your best efforts',
                    style: AppText.title.copyWith(
                      fontSize: 26,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    'Rolling-distance bests — the fastest stretch of each '
                    'distance anywhere in a run, not just aligned splits.',
                    style: AppText.body.copyWith(fontSize: 12.5),
                  ),
                ],
              ),
            ),
          ),
          records.when(
            data: (list) {
              if (list.isEmpty) {
                return const SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.emoji_events_outlined,
                    title: 'No records yet',
                    message:
                        'Finish a run and your fastest efforts will appear here.',
                  ),
                );
              }
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                sliver: SliverList.separated(
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.md),
                  itemBuilder: (context, i) => _RecordCard(
                    record: list[i],
                    useMiles: useMiles,
                  ),
                ),
              );
            },
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.lime,
                  ),
                ),
              ),
            ),
            error: (e, _) => SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text('$e', style: AppText.caption),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xxl)),
        ],
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.useMiles});

  final PersonalRecord record;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final improvement = record.improvementSeconds;
    return AppCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ActivityDetailScreen(activityId: record.activityId),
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
              border: Border.all(
                color: AppColors.lime.withValues(alpha: 0.22),
              ),
            ),
            child: Center(
              child: Text(
                record.label,
                style: AppText.metric(size: 17, color: AppColors.lime),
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
                      Fmt.pace(record.paceSecondsPerKm, useMiles: useMiles),
                      style: AppText.caption.copyWith(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Text(
                      '/${Fmt.unitLabelLower(useMiles: useMiles)}',
                      style: AppText.label.copyWith(fontSize: 8.5),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  Fmt.shortDate(record.achievedAt),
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
        ],
      ),
    );
  }
}

/// All configured PR distances, including ones with no record yet.
class PrDistanceList extends StatelessWidget {
  const PrDistanceList({super.key, required this.records});

  final List<PersonalRecord> records;

  @override
  Widget build(BuildContext context) {
    final achieved = {for (final r in records) r.distanceMeters.round()};
    final missing = Distances.defaultPrDistances
        .where((d) => !achieved.contains(d.meters.round()))
        .toList();
    if (missing.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeader(title: 'Not yet set'),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final d in missing)
              AppChip(label: d.label, icon: Icons.remove_rounded),
          ],
        ),
      ],
    );
  }
}
