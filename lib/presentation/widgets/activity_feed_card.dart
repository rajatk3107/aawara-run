import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../data/maps/static_map.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/engines/exercise_log.dart';
import '../../domain/models/activity.dart';
import '../../domain/models/sport.dart';
import '../screens/activity_detail_screen.dart';
import '../share/share_map.dart';
import 'photo_strip.dart';
import 'profile_avatar.dart';
import 'rebuild_progress.dart';
import 'route_map.dart';
import 'sport_picker_sheet.dart';

/// One number on a feed card: "Distance 5.06 km".
class FeedStat {
  const FeedStat(this.label, this.value, [this.unit]);

  final String label;
  final String value;
  final String? unit;

  @override
  String toString() => '$label: $value${unit == null ? '' : ' $unit'}';
}

/// The numbers a feed card shows for [a], chosen by sport the way Strava
/// does: distance, pace and time for runs; distance, climb and time for
/// rides; time, volume and sets for strength work. At most three.
List<FeedStat> feedStatsFor(ActivityRow a, {required bool useMiles}) {
  final sport = SportType.fromId(a.sportType);
  final unit = Fmt.unitLabelLower(useMiles: useMiles);
  final moving = Duration(
    milliseconds: a.movingMs > 0 ? a.movingMs : a.elapsedMs,
  );
  final hasDistance = a.distanceMeters >= 10;

  final time = FeedStat('Time', Fmt.durationShort(moving));
  final distance = hasDistance
      ? FeedStat(
          'Distance',
          Fmt.distance(a.distanceMeters, useMiles: useMiles),
          unit,
        )
      : null;
  final pace = hasDistance && a.avgPaceSecondsPerKm > 0
      ? FeedStat(
          'Pace',
          Fmt.pace(a.avgPaceSecondsPerKm, useMiles: useMiles),
          '/$unit',
        )
      : null;
  final speed = hasDistance && a.avgSpeedKmh > 0
      ? FeedStat(
          'Speed',
          (useMiles ? a.avgSpeedKmh / 1.609344 : a.avgSpeedKmh).toStringAsFixed(
            1,
          ),
          useMiles ? 'mph' : 'km/h',
        )
      : null;
  final climb = a.elevationGain >= 1
      ? FeedStat('Elev Gain', Fmt.elevation(a.elevationGain), 'm')
      : null;
  final heart = a.avgHeartRate != null && a.avgHeartRate! > 0
      ? FeedStat('Avg HR', '${a.avgHeartRate}', 'bpm')
      : null;
  final calories = a.calories > 0
      ? FeedStat('Calories', Fmt.thousands(a.calories), 'Cal')
      : null;

  // Workouts imported before strength totals were kept: work them out
  // from the exercise list in the description.
  final derived =
      a.totalWeightKg == null && a.totalSets == null && a.totalReps == null
      ? ExerciseLog.totals(ExerciseLog.parse(a.description))
      : null;
  final weight = a.totalWeightKg ?? derived?.weightKg;
  final setCount = a.totalSets ?? derived?.sets;
  final repCount = a.totalReps ?? derived?.reps;
  final volume = weight != null && weight > 0
      ? FeedStat(
          'Volume',
          Fmt.thousands(useMiles ? weight * 2.20462 : weight),
          useMiles ? 'lb' : 'kg',
        )
      : null;
  final sets = setCount != null && setCount > 0
      ? FeedStat('Sets', '$setCount')
      : null;
  final reps = repCount != null && repCount > 0
      ? FeedStat('Reps', '$repCount')
      : null;

  final List<FeedStat?> picked;
  if (volume != null || sets != null || reps != null) {
    picked = [time, volume, sets, reps];
  } else if (!hasDistance) {
    picked = [time, heart, calories];
  } else {
    picked = switch (sport.category) {
      SportCategory.cycle => [distance, climb ?? speed, time],
      SportCategory.water => [distance, time, heart],
      SportCategory.foot when sport.countsTowardRunRecords => [
        distance,
        pace,
        time,
      ],
      SportCategory.foot => [distance, climb ?? pace, time],
      _ => [time, distance, heart ?? calories],
    };
  }
  return [for (final s in picked) ?s].take(3).toList();
}

/// Where the activity came from, for the card's header line.
String feedSourceLabel(ActivityRow a) {
  if (a.source == 'imported') {
    return (a.externalId ?? '').startsWith('strava:') ? 'Strava' : 'Imported';
  }
  if (a.isManual) return 'Manual entry';
  return 'Aawara Run';
}

/// An activity as a feed post: who and when, the name, the description,
/// the key numbers for its sport, achievements, then the map (only when
/// there is a route) and photos. Shared by Home and the activity lists.
class ActivityFeedCard extends ConsumerWidget {
  const ActivityFeedCard({
    super.key,
    required this.activity,
    required this.useMiles,
    this.showMenu = true,
  });

  final ActivityRow activity;
  final bool useMiles;

  /// Rename / delete menu in the header.
  final bool showMenu;

  static const double mediaHeight = 220;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = activity;
    final sport = SportType.fromId(a.sportType);
    final profile = ref.watch(profileProvider).valueOrNull ?? const Profile();
    final now = ref.watch(clockProvider)();
    final efforts =
        ref.watch(activityBestEffortsProvider(a.id)).valueOrNull ??
        const <BestEffort>[];
    final medals = [
      for (final e in efforts)
        if (e.rank != null && e.rank! <= 3) e,
    ]..sort(_byImportance);
    final stats = feedStatsFor(a, useMiles: useMiles);
    final description = a.description?.trim() ?? '';
    final hasRoute = !a.isManual && a.pointCount >= 2;

    return Material(
      color: AppColors.surface,
      child: InkWell(
        key: Key('feed-card-${a.id}'),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => ActivityDetailScreen(activityId: a.id),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.lg,
                showMenu ? AppSpace.xs : AppSpace.lg,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileAvatar(profile: profile, size: 42),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.bodyStrong.copyWith(fontSize: 14.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${Fmt.feedDate(a.startedAt, now: now)} · '
                          '${feedSourceLabel(a)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.caption.copyWith(fontSize: 12),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            Icon(
                              sportIcon(sport),
                              size: 14,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              sport.label,
                              style: AppText.caption.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (showMenu) ActivityMenuButton(activity: a),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.lg,
                AppSpace.lg,
                0,
              ),
              child: Text(
                a.name,
                style: AppText.title.copyWith(
                  fontSize: 22,
                  letterSpacing: -0.5,
                  height: 1.15,
                ),
              ),
            ),
            if (description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.sm,
                  AppSpace.lg,
                  0,
                ),
                child: Text(
                  description,
                  key: const Key('feed-description'),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.body.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            if (stats.isNotEmpty || medals.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg,
                  0,
                ),
                child: _StatsRow(
                  stats: medals.isEmpty ? stats : stats.take(2).toList(),
                  medals: medals,
                ),
              ),
            if (medals.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg,
                  0,
                ),
                child: _HighlightBanner(effort: medals.first),
              ),
            _Media(activityId: a.id, hasRoute: hasRoute),
          ],
        ),
      ),
    );
  }

  /// Best rank first; among equal ranks the longer distance.
  static int _byImportance(BestEffort a, BestEffort b) {
    final byRank = a.rank!.compareTo(b.rank!);
    return byRank != 0 ? byRank : b.distanceMeters.compareTo(a.distanceMeters);
  }
}

const _medalColors = {
  1: AppColors.lime,
  2: Color(0xFFB9BDC7),
  3: Color(0xFFCB8A55),
};

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats, required this.medals});

  final List<FeedStat> stats;
  final List<BestEffort> medals;

  @override
  Widget build(BuildContext context) {
    final ranks = {for (final m in medals) m.rank!}.toList()..sort();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (i, s) in stats.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpace.xl),
                  _Stat(stat: s),
                ],
              ],
            ),
          ),
        ),
        if (medals.isNotEmpty) ...[
          const SizedBox(width: AppSpace.md),
          Column(
            key: const Key('feed-achievements'),
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Achievements',
                style: AppText.caption.copyWith(fontSize: 12),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final r in ranks)
                    Icon(
                      Icons.military_tech_rounded,
                      size: 22,
                      color: _medalColors[r],
                    ),
                  const SizedBox(width: 2),
                  Text('${medals.length}', style: AppText.metric(size: 26)),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.stat});

  final FeedStat stat;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(stat.label, style: AppText.caption.copyWith(fontSize: 12)),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(stat.value, style: AppText.metric(size: 28)),
            if (stat.unit != null) ...[
              const SizedBox(width: 3),
              Text(
                stat.unit!,
                style: AppText.metric(size: 17, color: AppColors.textSecondary),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// "Your 2nd fastest 5K!" — the best achievement on the activity.
class _HighlightBanner extends StatelessWidget {
  const _HighlightBanner({required this.effort});

  final BestEffort effort;

  @override
  Widget build(BuildContext context) {
    final rank = effort.rank!;
    final ordinal = switch (rank) {
      2 => '2nd ',
      3 => '3rd ',
      _ => '',
    };
    final gain = effort.improvementSeconds;
    return Container(
      key: const Key('feed-highlight'),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(
            rank == 1
                ? Icons.emoji_events_rounded
                : Icons.military_tech_rounded,
            size: 30,
            color: _medalColors[rank],
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your ${ordinal}fastest ${effort.label}!',
                  style: AppText.bodyStrong.copyWith(fontSize: 14),
                ),
                if (gain != null && gain > 0) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '▼ ${Fmt.durationShort(Duration(seconds: gain))}',
                      style: AppText.caption.copyWith(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The map (only for activities with a route) and photos. Nothing at all
/// for an activity with neither, like a gym session.
class _Media extends ConsumerWidget {
  const _Media({required this.activityId, required this.hasRoute});

  final String activityId;
  final bool hasRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final photos =
        ref.watch(activityPhotosProvider(activityId)).valueOrNull ?? const [];
    final count = (hasRoute ? 1 : 0) + photos.length;
    if (count == 0) return const SizedBox(height: AppSpace.lg);

    Widget item(int i, double width) {
      final mapIndex = hasRoute ? 0 : -1;
      if (i == mapIndex) {
        return _FeedMap(activityId: activityId, width: width);
      }
      final photo = photos[i - (hasRoute ? 1 : 0)];
      return SizedBox(
        key: const Key('feed-photo'),
        width: width,
        height: ActivityFeedCard.mediaHeight,
        child: PhotoImage(photo.path, cacheWidth: 900),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: LayoutBuilder(
        builder: (context, box) {
          // One item fills the width edge to edge; more scroll sideways
          // with the next one peeking in.
          if (count == 1) return item(0, box.maxWidth);
          final width = box.maxWidth - AppSpace.xxl * 1.5;
          return SizedBox(
            height: ActivityFeedCard.mediaHeight,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              itemCount: count,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpace.sm),
              itemBuilder: (context, i) => ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: item(i, width),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A real street map under the route, like Strava's feed. While tiles
/// load it is a plain panel; offline (or with online maps turned off) it
/// is the drawn route on its own.
class _FeedMap extends ConsumerWidget {
  const _FeedMap({required this.activityId, required this.width});

  final String activityId;
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final track = ref.watch(activityTrackProvider(activityId)).valueOrNull;
    final (source, offline) = ref.watch(mapAppearanceProvider);
    const height = ActivityFeedCard.mediaHeight;

    Widget drawn() => RouteMap(
      key: const Key('feed-drawn-map'),
      points: track ?? const [],
      height: height,
      strokeWidth: 2.4,
      padding: 24,
      borderRadius: 0,
      showEndMarker: true,
    );

    if (track == null) {
      return Container(width: width, height: height, color: _mapBackdrop);
    }
    if (offline || track.length < 2) return drawn();

    final map = ref.watch(
      feedMapProvider(
        StaticMapKey(
          activityId,
          Size(width, height),
          source.id,
          const EdgeInsets.fromLTRB(28, 28, 28, 34),
        ),
      ),
    );
    return map.when(
      loading: () =>
          Container(width: width, height: height, color: _mapBackdrop),
      error: (_, _) => drawn(),
      data: (m) => m == null
          ? drawn()
          : SizedBox(
              key: const Key('feed-real-map'),
              width: width,
              height: height,
              child: CustomPaint(
                painter: RealMapPainter(m, [
                  for (final p in track) (p.lat, p.lon),
                ], routeWidth: 3.4),
              ),
            ),
    );
  }
}

const _mapBackdrop = Color(0xFF1B1D22);

/// Rename / delete for one activity.
class ActivityMenuButton extends ConsumerWidget {
  const ActivityMenuButton({super.key, required this.activity});

  final ActivityRow activity;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      icon: const Icon(
        Icons.more_horiz_rounded,
        size: 20,
        color: AppColors.textTertiary,
      ),
      color: AppColors.surfaceHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      onSelected: (value) async {
        final repo = ref.read(activityRepositoryProvider);
        switch (value) {
          case 'rename':
            final name = await _promptRename(context, activity.name);
            if (name != null && name.trim().isNotEmpty) {
              await repo.rename(activity.id, name.trim());
            }
          case 'delete':
            final ok = await _confirmDelete(context);
            if (ok == true) {
              if (!context.mounted) return;
              await withRebuildProgress(
                context,
                (onProgress) => ref
                    .read(recordsServiceProvider)
                    .deleteActivity(
                      activity.id,
                      customDistances:
                          ref
                              .read(settingsProvider)
                              .valueOrNull
                              ?.customPrDistances ??
                          const [],
                      onProgress: onProgress,
                    ),
              );
            }
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'rename',
          child: Text('Rename', style: AppText.body),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text(
            'Delete',
            style: TextStyle(color: AppColors.danger, fontSize: 14),
          ),
        ),
      ],
    );
  }

  Future<String?> _promptRename(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Rename activity'),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: AppText.bodyStrong,
          decoration: const InputDecoration(
            hintText: 'Activity name',
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.hairline),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColors.lime),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save', style: TextStyle(color: AppColors.lime)),
          ),
        ],
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete activity?'),
        content: const Text(
          'This permanently removes the activity and its GPS data.',
          style: AppText.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
  }
}
