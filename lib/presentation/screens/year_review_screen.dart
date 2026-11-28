import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../application/year_review_provider.dart';
import '../../core/theme/app_theme.dart';
import '../share/share_card.dart' show shareCardSize;
import '../share/share_targets.dart';
import '../share/year_cards.dart';
import '../widgets/common.dart';

/// A year as two cards to look at and share: totals, then highlights.
class YearReviewScreen extends ConsumerStatefulWidget {
  const YearReviewScreen({super.key, required this.year});

  final int year;

  @override
  ConsumerState<YearReviewScreen> createState() => _YearReviewScreenState();
}

class _YearReviewScreenState extends ConsumerState<YearReviewScreen> {
  final _keys = [GlobalKey(), GlobalKey()];
  static const _pages = ['Totals', 'Highlights'];
  int _page = 0;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final review = ref.watch(yearReviewProvider(widget.year));
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: Text('${widget.year} in review'),
      ),
      body: review.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.lime),
        ),
        error: (e, _) => Center(child: Text('$e', style: AppText.caption)),
        data: (r) => r == null
            ? Center(
                child: Text(
                  'No activities in ${widget.year}',
                  style: AppText.body.copyWith(color: AppColors.textSecondary),
                ),
              )
            : SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.lg,
                        vertical: AppSpace.sm,
                      ),
                      child: Row(
                        children: [
                          for (final (i, name) in _pages.indexed)
                            Padding(
                              padding: const EdgeInsets.only(
                                right: AppSpace.sm,
                              ),
                              child: AppChip(
                                key: Key('year-page-$i'),
                                label: name,
                                selected: _page == i,
                                onTap: () => setState(() => _page = i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 9 / 16,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            child: FittedBox(
                              child: RepaintBoundary(
                                key: _keys[_page],
                                child: SizedBox.fromSize(
                                  size: shareCardSize,
                                  child: _page == 0
                                      ? YearTotalsCard(
                                          stats: r.stats,
                                          useMiles: useMiles,
                                        )
                                      : YearHighlightsCard(
                                          review: r,
                                          useMiles: useMiles,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.md,
                        vertical: AppSpace.sm,
                      ),
                      child: ShareTargetsBar(
                        busy: _busy,
                        onTarget: (t) async {
                          setState(() => _busy = true);
                          await sendCard(
                            context,
                            ref,
                            _keys[_page],
                            t,
                            fileStem:
                                'aawara-${widget.year}-'
                                '${_pages[_page].toLowerCase()}',
                          );
                          if (mounted) setState(() => _busy = false);
                        },
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
