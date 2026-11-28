import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/sport.dart';
import '../widgets/common.dart';
import '../widgets/rebuild_progress.dart';

/// Activities within a day of one, nearest in time first.
final mergeCandidatesProvider = FutureProvider.autoDispose
    .family<List<ActivityRow>, String>(
      (ref, id) => ref.watch(activityRepositoryProvider).mergeCandidates(id),
    );

/// Pick activities to combine with [activityId]. Pops with how many
/// activities became one, or null when nothing changed.
class MergeScreen extends ConsumerStatefulWidget {
  const MergeScreen({super.key, required this.activityId});

  final String activityId;

  @override
  ConsumerState<MergeScreen> createState() => _MergeScreenState();
}

class _MergeScreenState extends ConsumerState<MergeScreen> {
  final _picked = <String>{};
  bool _busy = false;

  Future<void> _merge() async {
    final n = _picked.length + 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceRaised,
        title: Text('Merge $n activities into one?'),
        content: Text(
          'Their details, photos and heart rate are combined into this '
          'one, and the other ${n - 1} ${n == 2 ? 'is' : 'are'} removed. '
          "This can't be undone.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            key: const Key('merge-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Merge'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final custom =
        ref.read(settingsProvider).valueOrNull?.customPrDistances ??
        const <double>[];
    try {
      await withRebuildProgress(
        context,
        (onProgress) => ref
            .read(mergeServiceProvider)
            .merge(
              widget.activityId,
              _picked.toList(),
              customDistances: custom,
              onProgress: onProgress,
            ),
      );
    } catch (e) {
      if (mounted) setState(() => _busy = false);
      messenger.showSnackBar(SnackBar(content: Text("Couldn't merge: $e")));
      return;
    }
    if (mounted) navigator.pop(n);
  }

  @override
  Widget build(BuildContext context) {
    final candidates = ref.watch(mergeCandidatesProvider(widget.activityId));
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final n = _picked.length + 1;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Merge activities'),
      ),
      body: candidates.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.lime),
        ),
        error: (e, _) => Center(child: Text('$e', style: AppText.caption)),
        data: (rows) => rows.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpace.xxl),
                  child: Text(
                    'No other activities within a day of this one.',
                    textAlign: TextAlign.center,
                    style: AppText.body.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.sm,
                      AppSpace.lg,
                      AppSpace.md,
                    ),
                    child: Text(
                      'Pick the activities to combine with this one. The same '
                      'run saved twice becomes one; separate parts are joined '
                      'end to end. Details, photos and heart rate are kept '
                      'from all of them.',
                      style: AppText.caption,
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      children: [
                        for (final r in rows)
                          CheckboxListTile(
                            key: Key('merge-pick-${r.id}'),
                            value: _picked.contains(r.id),
                            activeColor: AppColors.lime,
                            checkColor: AppColors.onLime,
                            onChanged: _busy
                                ? null
                                : (on) => setState(
                                    () => on == true
                                        ? _picked.add(r.id)
                                        : _picked.remove(r.id),
                                  ),
                            title: Text(r.name, style: AppText.bodyStrong),
                            subtitle: Text(
                              '${Fmt.dateWithYear(r.startedAt)} · '
                              '${Fmt.timeOfDay(r.startedAt)} · '
                              '${SportType.fromId(r.sportType).label} · '
                              '${Fmt.distance(r.distanceMeters, useMiles: useMiles)} '
                              '${Fmt.unitLabelLower(useMiles: useMiles)}',
                              style: AppText.caption,
                            ),
                          ),
                      ],
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpace.lg),
                      child: LimeButton(
                        key: const Key('merge-go'),
                        label: _picked.isEmpty
                            ? 'Pick at least one'
                            : 'Merge $n activities',
                        icon: Icons.merge_rounded,
                        onPressed: _picked.isEmpty || _busy ? null : _merge,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
