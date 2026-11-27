import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/engines/monthly_recap.dart';
import '../../domain/models/sport.dart';
import '../share/recap_card.dart';
import '../share/share_card.dart' show shareCardSize;
import '../share/share_targets.dart';

/// A month of training as a story image, with switches for the profile
/// photo and the comparison with the month before.
class MonthlyRecapScreen extends ConsumerStatefulWidget {
  const MonthlyRecapScreen({super.key, this.sport});

  /// Limits the recap to one sport; null counts every activity.
  final SportType? sport;

  @override
  ConsumerState<MonthlyRecapScreen> createState() => _MonthlyRecapScreenState();
}

class _MonthlyRecapScreenState extends ConsumerState<MonthlyRecapScreen> {
  final _captureKey = GlobalKey();
  DateTime? _month;
  bool _showAthlete = true;
  bool _compare = true;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider)();
    final thisMonth = DateTime(now.year, now.month);
    final month = _month ?? thisMonth;
    final all = ref.watch(factsProvider).valueOrNull ?? const [];
    final sport = widget.sport;
    final facts =
        sport == null ? all : [for (final f in all) if (f.sport == sport) f];
    final profile = ref.watch(profileProvider).valueOrNull;
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    final stats = MonthlyRecap.compute(facts, month);
    final isCurrent = month == thisMonth;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('Monthly recap'),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  key: const Key('recap-prev'),
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(
                      () => _month = DateTime(month.year, month.month - 1)),
                ),
                Expanded(
                  child: Center(
                    child: Text(DateFormat('MMMM y').format(month),
                        style: AppText.bodyStrong),
                  ),
                ),
                IconButton(
                  key: const Key('recap-next'),
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: isCurrent
                      ? null
                      : () => setState(() =>
                          _month = DateTime(month.year, month.month + 1)),
                ),
              ],
            ),
            Expanded(
              child: Center(
                child: AspectRatio(
                  aspectRatio: 9 / 16,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: FittedBox(
                      child: RepaintBoundary(
                        key: _captureKey,
                        child: SizedBox.fromSize(
                          size: shareCardSize,
                          child: RecapCard(
                            stats: stats,
                            athleteName: profile?.displayName,
                            athletePhotoPath: profile?.photoPath,
                            showAthlete: _showAthlete,
                            compare: _compare,
                            useMiles: useMiles,
                            sport: sport,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
              child: Row(
                children: [
                  Expanded(
                    child: _toggle('Profile', const Key('recap-athlete'),
                        _showAthlete, (v) => setState(() => _showAthlete = v)),
                  ),
                  Expanded(
                    child: _toggle('Compare', const Key('recap-compare'),
                        _compare, (v) => setState(() => _compare = v)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpace.md, vertical: AppSpace.sm),
              child: ShareTargetsBar(
                busy: _busy,
                onTarget: (t) async {
                  setState(() => _busy = true);
                  await sendCard(context, ref, _captureKey, t,
                      fileStem:
                          'aawara-recap-${DateFormat('yyyy-MM').format(month)}');
                  if (mounted) setState(() => _busy = false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _toggle(
          String label, Key key, bool value, ValueChanged<bool> onChanged) =>
      Row(
        children: [
          Flexible(child: Text(label, style: AppText.caption)),
          Switch(
            key: key,
            value: value,
            activeThumbColor: AppColors.lime,
            onChanged: onChanged,
          ),
        ],
      );
}
