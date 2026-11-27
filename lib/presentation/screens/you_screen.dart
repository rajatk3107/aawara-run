import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/repositories/gear_repository.dart';
import '../../data/repositories/profile_repository.dart';
import '../../domain/models/activity_details.dart';
import '../../domain/models/activity_filter.dart';
import '../../domain/models/sport.dart';
import '../widgets/photo_grid.dart';
import '../widgets/activity_list.dart';
import '../widgets/common.dart';
import '../widgets/profile_avatar.dart';
import 'manual_activity_screen.dart';
import 'profile_edit_screen.dart';
import 'statistics_screen.dart';
import 'trophies_screen.dart';
import 'settings_screen.dart';
import 'shoe_edit_screen.dart';

enum _YouSection { activities, photos, shoes }

/// You tab: profile header, then your activities or your shoes.
class YouScreen extends ConsumerStatefulWidget {
  const YouScreen({super.key});

  @override
  ConsumerState<YouScreen> createState() => _YouScreenState();
}

class _YouScreenState extends ConsumerState<YouScreen> {
  _YouSection _section = _YouSection.activities;
  ActivityFilter _filter = const ActivityFilter();
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearFilters() {
    _search.clear();
    setState(() => _filter = const ActivityFilter());
  }

  /// A chip that opens a menu of [options]; [selected] marks a non-default
  /// choice.
  Widget _menuChip<T>({
    required String key,
    required String label,
    required bool selected,
    required List<(T, String)> options,
    required void Function(T value) onPick,
  }) => Padding(
    padding: const EdgeInsets.only(right: AppSpace.sm),
    child: PopupMenuButton<int>(
      key: Key(key),
      color: AppColors.surfaceHigh,
      onSelected: (i) => onPick(options[i].$1),
      itemBuilder: (_) => [
        for (var i = 0; i < options.length; i++)
          PopupMenuItem(
            value: i,
            child: Text(options[i].$2, style: AppText.body),
          ),
      ],
      child: AppChip(label: label, selected: selected, trailing: '▾'),
    ),
  );

  Widget _filterBar() {
    final rows = ref.watch(activitiesProvider).valueOrNull ?? const [];
    final sports = {
      for (final r in rows) SportType.fromId(r.sportType),
    }.toList()..sort((a, b) => a.index.compareTo(b.index));
    final f = _filter;
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const Key('activity-search'),
          controller: _search,
          textInputAction: TextInputAction.search,
          // Without this the field keeps focus after you tap elsewhere, and
          // the keyboard comes back whenever you return to this tab.
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          style: AppText.body,
          decoration: InputDecoration(
            hintText: 'Search activities',
            prefixIcon: const Icon(Icons.search_rounded, size: 20),
            suffixIcon: f.query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: () {
                      _search.clear();
                      setState(() => _filter = _filter.copyWith(query: ''));
                    },
                  ),
            isDense: true,
          ),
          onChanged: (q) =>
              setState(() => _filter = _filter.copyWith(query: q)),
        ),
        const SizedBox(height: AppSpace.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _menuChip<SportType?>(
                key: 'filter-sport',
                label: f.sport?.label ?? 'All sports',
                selected: f.sport != null,
                options: [
                  (null, 'All sports'),
                  for (final sp in sports) (sp, sp.label),
                ],
                onPick: (v) => setState(
                  () => _filter = v == null
                      ? _filter.copyWith(clearSport: true)
                      : _filter.copyWith(sport: v),
                ),
              ),
              _menuChip<DistanceBand>(
                key: 'filter-distance',
                label: f.distance.labelFor(useMiles: useMiles),
                selected: f.distance != DistanceBand.any,
                options: [
                  for (final b in DistanceBand.values)
                    (b, b.labelFor(useMiles: useMiles)),
                ],
                onPick: (v) =>
                    setState(() => _filter = _filter.copyWith(distance: v)),
              ),
              _menuChip<DateWindow>(
                key: 'filter-date',
                label: f.date.label,
                selected: f.date != DateWindow.any,
                options: [for (final w in DateWindow.values) (w, w.label)],
                onPick: (v) =>
                    setState(() => _filter = _filter.copyWith(date: v)),
              ),
              _menuChip<ActivityTag?>(
                key: 'filter-tag',
                label: f.tag?.label ?? 'Any tag',
                selected: f.tag != null,
                options: [
                  (null, 'Any tag'),
                  for (final t in ActivityTag.values) (t, t.label),
                ],
                onPick: (v) => setState(
                  () => _filter = v == null
                      ? _filter.copyWith(clearTag: true)
                      : _filter.copyWith(tag: v),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider).valueOrNull ?? const Profile();
    final activities = ref.watch(activitiesProvider).valueOrNull ?? const [];
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final totalMeters = activities.fold<double>(
      0,
      (sum, a) => sum + a.distanceMeters,
    );
    final count = activities.length;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.md,
              AppSpace.sm,
              AppSpace.lg,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('YOU', style: AppText.sectionTitle),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Settings',
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: AppColors.textSecondary,
                        ),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsScreen(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Row(
                    children: [
                      ProfileAvatar(profile: profile, size: 68),
                      const SizedBox(width: AppSpace.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.displayName,
                              style: AppText.title.copyWith(fontSize: 24),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '$count ${count == 1 ? 'activity' : 'activities'}'
                              ' · ${Fmt.distance(totalMeters, useMiles: useMiles, decimals: 1)}'
                              ' ${Fmt.unitLabelLower(useMiles: useMiles)}',
                              style: AppText.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.sm),
                    child: GhostButton(
                      label: 'Edit profile',
                      icon: Icons.edit_outlined,
                      height: 44,
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ProfileEditScreen(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.sm),
                    child: Row(
                      children: [
                        Expanded(
                          child: GhostButton(
                            key: const Key('open-stats'),
                            label: 'Statistics',
                            icon: Icons.bar_chart_rounded,
                            height: 44,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const StatisticsScreen(),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: GhostButton(
                            key: const Key('open-trophies'),
                            label:
                                'Trophies · ${ref.watch(trophyCaseProvider).valueOrNull?.earnedCount ?? 0}',
                            icon: Icons.emoji_events_outlined,
                            height: 44,
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const TrophiesScreen(),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpace.sm),
                    child: SegmentedButton<_YouSection>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: _YouSection.activities,
                          label: Text('Activities'),
                        ),
                        ButtonSegment(
                          value: _YouSection.photos,
                          label: Text('Photos'),
                        ),
                        ButtonSegment(
                          value: _YouSection.shoes,
                          label: Text('Shoes'),
                        ),
                      ],
                      selected: {_section},
                      onSelectionChanged: (s) =>
                          setState(() => _section = s.first),
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? AppColors.lime
                              : AppColors.surfaceRaised,
                        ),
                        foregroundColor: WidgetStateProperty.resolveWith(
                          (states) => states.contains(WidgetState.selected)
                              ? AppColors.onLime
                              : AppColors.textPrimary,
                        ),
                        side: const WidgetStatePropertyAll(
                          BorderSide(color: AppColors.hairline),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_section == _YouSection.activities) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.md,
              ),
              sliver: SliverToBoxAdapter(
                child: GhostButton(
                  label: 'Add manual activity',
                  icon: Icons.add_rounded,
                  height: 44,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ManualActivityScreen(),
                    ),
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.md,
              ),
              sliver: SliverToBoxAdapter(child: _filterBar()),
            ),
            ActivityListSliver(filter: _filter, onClearFilters: _clearFilters),
          ] else if (_section == _YouSection.photos)
            const PhotoGridSliver()
          else
            const _ShoesSliver(),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpace.xxl)),
        ],
      ),
    );
  }
}

class _ShoesSliver extends ConsumerWidget {
  const _ShoesSliver();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoes = ref.watch(shoesProvider).valueOrNull ?? const [];
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final active = shoes.where((s) => !s.isRetired).toList();
    final retired = shoes.where((s) => s.isRetired).toList();

    void edit([GearWithDistance? shoe]) => Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ShoeEditScreen(shoe: shoe?.gear)));

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
      sliver: SliverList.list(
        children: [
          if (shoes.isEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpace.lg),
              child: Text(
                'Add your shoes to track how far each pair has gone and '
                'know when to replace them.',
                style: AppText.body.copyWith(color: AppColors.textSecondary),
              ),
            ),
          for (final s in active) ...[
            _ShoeCard(shoe: s, useMiles: useMiles, onTap: () => edit(s)),
            const SizedBox(height: AppSpace.md),
          ],
          LimeButton(
            label: 'Add shoe',
            icon: Icons.add_rounded,
            height: 48,
            onPressed: edit,
          ),
          if (retired.isNotEmpty)
            Theme(
              data: Theme.of(
                context,
              ).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(
                  'Retired (${retired.length})',
                  style: AppText.bodyStrong,
                ),
                children: [
                  for (final s in retired) ...[
                    _ShoeCard(
                      shoe: s,
                      useMiles: useMiles,
                      onTap: () => edit(s),
                    ),
                    const SizedBox(height: AppSpace.md),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _ShoeCard extends StatelessWidget {
  const _ShoeCard({
    required this.shoe,
    required this.useMiles,
    required this.onTap,
  });

  final GearWithDistance shoe;
  final bool useMiles;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = shoe.gear;
    final subtitle = [
      g.brand,
      g.model,
    ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' · ');
    final unit = Fmt.unitLabelLower(useMiles: useMiles);
    final progress = g.alertMeters <= 0
        ? 0.0
        : (shoe.totalMeters / g.alertMeters);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            g.name,
                            style: AppText.bodyStrong,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (g.isDefault) ...[
                          const SizedBox(width: AppSpace.sm),
                          Text(
                            'DEFAULT',
                            style: AppText.label.copyWith(
                              color: AppColors.lime,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (subtitle.isNotEmpty)
                      Text(subtitle, style: AppText.caption),
                  ],
                ),
              ),
              Text(
                '${Fmt.distance(shoe.totalMeters, useMiles: useMiles, decimals: 0)} $unit',
                style: AppText.metric(size: 24),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          ProgressBar(
            value: progress.clamp(0.0, 1.0),
            color: shoe.alertReached ? AppColors.warning : AppColors.lime,
          ),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              Text(
                'Replace at ${Fmt.distance(g.alertMeters, useMiles: useMiles, decimals: 0)} $unit',
                style: AppText.caption,
              ),
              const Spacer(),
              if (shoe.alertReached)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: Text(
                    'Replace soon',
                    style: AppText.caption.copyWith(
                      color: AppColors.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
