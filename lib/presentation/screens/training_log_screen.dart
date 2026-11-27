import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/engines/progress_engine.dart';
import '../widgets/common.dart';
import 'activity_detail_screen.dart';

/// Every week as a row of seven days; each active day is a circle sized by
/// the time spent moving. Newest week first.
class TrainingLogScreen extends ConsumerWidget {
  const TrainingLogScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facts = ref.watch(factsProvider).valueOrNull;
    final now = ref.watch(clockProvider)();
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;

    Widget body;
    if (facts == null) {
      body = const Center(
          child: CircularProgressIndicator(color: AppColors.lime));
    } else if (facts.isEmpty) {
      body = const EmptyState(
        icon: Icons.calendar_view_week_rounded,
        title: 'Nothing logged yet',
        message: 'Your weeks of training will show up here.',
      );
    } else {
      final earliest = facts
          .map((f) => f.startedAt)
          .reduce((a, b) => a.isBefore(b) ? a : b);
      final thisWeek = ProgressEngine.mondayOf(now);
      final firstWeek = ProgressEngine.mondayOf(earliest);
      final weeks =
          (thisWeek.difference(firstWeek).inHours / 24).round() ~/ 7 + 1;
      body = Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpace.lg, AppSpace.sm, AppSpace.lg, AppSpace.sm),
            child: Row(
              children: [
                const SizedBox(width: 68),
                for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                      child: Center(child: Text(d, style: AppText.label))),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.hairline),
          Expanded(
            child: ListView.separated(
              itemCount: weeks,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, color: AppColors.hairline),
              itemBuilder: (context, i) {
                final start =
                    DateTime(thisWeek.year, thisWeek.month, thisWeek.day - 7 * i);
                final end = DateTime(start.year, start.month, start.day + 6);
                return _WeekRow(
                  weekStart: start,
                  days: ProgressEngine.byDay(facts, start, end),
                  useMiles: useMiles,
                );
              },
            ),
          ),
        ],
      );
    }

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Training log'),
      ),
      body: body,
    );
  }
}

class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.weekStart,
    required this.days,
    required this.useMiles,
  });

  final DateTime weekStart;
  final Map<DateTime, List<ActivityFacts>> days;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final total = days.values
        .expand((l) => l)
        .fold<double>(0, (s, f) => s + f.distanceMeters);
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg, vertical: AppSpace.sm),
      child: Row(
        children: [
          SizedBox(
            width: 68,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(DateFormat('d MMM').format(weekStart),
                    style: AppText.bodyStrong.copyWith(fontSize: 12.5)),
                Text(
                  total > 0
                      ? '${Fmt.distance(total, useMiles: useMiles, decimals: 1)} '
                          '${Fmt.unitLabelLower(useMiles: useMiles)}'
                      : '—',
                  style: AppText.caption.copyWith(fontSize: 10.5),
                ),
              ],
            ),
          ),
          for (var d = 0; d < 7; d++)
            Expanded(
              child: SizedBox(
                height: 48,
                child: Center(
                  child: _bubble(
                    context,
                    days[DateTime(
                        weekStart.year, weekStart.month, weekStart.day + d)],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _bubble(BuildContext context, List<ActivityFacts>? list) {
    if (list == null || list.isEmpty) {
      return Container(
        width: 4,
        height: 4,
        decoration: const BoxDecoration(
            shape: BoxShape.circle, color: AppColors.chartTrack),
      );
    }
    final minutes = list.fold<int>(0, (s, f) => s + f.moving.inMinutes);
    final size = 14 + 26 * (minutes / 90).clamp(0.0, 1.0);
    final meters = list.fold<double>(0, (s, f) => s + f.distanceMeters);
    return GestureDetector(
      key: const Key('log-bubble'),
      onTap: () => _open(context, list),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.lime.withValues(alpha: 0.85),
        ),
        child: size >= 28 && meters > 0
            ? Text(
                Fmt.distance(meters, useMiles: useMiles, decimals: 1),
                style: AppText.caption.copyWith(
                    fontSize: 9,
                    color: AppColors.onLime,
                    fontWeight: FontWeight.w700),
              )
            : null,
      ),
    );
  }

  void _open(BuildContext context, List<ActivityFacts> list) {
    void push(String id) => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ActivityDetailScreen(activityId: id)));
    final ids = [for (final f in list) if (f.id != null) f];
    if (ids.isEmpty) return;
    if (ids.length == 1) {
      push(ids.first.id!);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final f in ids)
              ListTile(
                title: Text(f.sport.label, style: AppText.bodyStrong),
                subtitle: Text(
                  '${Fmt.timeOfDay(f.startedAt)} · '
                  '${Fmt.distance(f.distanceMeters, useMiles: useMiles, decimals: 1)} '
                  '${Fmt.unitLabelLower(useMiles: useMiles)}',
                  style: AppText.caption,
                ),
                onTap: () {
                  Navigator.of(sheet).pop();
                  push(f.id!);
                },
              ),
          ],
        ),
      ),
    );
  }
}
