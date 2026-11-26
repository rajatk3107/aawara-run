import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../domain/models/activity.dart';
import 'activity_charts.dart';
import 'common.dart';

/// Splits table with KM / MI tabs.
///
/// Both split sets are always computed and stored, so the runner can inspect
/// either unit regardless of which one the app displays by default. The tab
/// starts on the preferred unit but is freely switchable.
class SplitsTable extends StatefulWidget {
  const SplitsTable({
    super.key,
    required this.kmSplits,
    required this.mileSplits,
    required this.useMiles,
    this.title = 'Splits',
    this.showHeader = true,
    this.showBars = true,
  });

  final List<RunSplit> kmSplits;
  final List<RunSplit> mileSplits;

  /// Preferred unit — sets the initial tab only.
  final bool useMiles;
  final String title;
  final bool showHeader;

  /// When true, renders the proportional bar chart instead of the plain rows.
  final bool showBars;

  @override
  State<SplitsTable> createState() => _SplitsTableState();
}

class _SplitsTableState extends State<SplitsTable> {
  late bool _miles = widget.useMiles;

  @override
  void didUpdateWidget(covariant SplitsTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Follow the preference if it changes while this table is on screen,
    // unless the user has already picked a tab themselves.
    if (oldWidget.useMiles != widget.useMiles) {
      _miles = widget.useMiles;
    }
  }

  @override
  Widget build(BuildContext context) {
    final splits = _miles ? widget.mileSplits : widget.kmSplits;
    if (splits.isEmpty) return const SizedBox.shrink();

    final paces = splits
        .where((s) => !s.isPartial)
        .map((s) => s.paceSecondsPerKm)
        .toList();
    final fastest = paces.isEmpty ? 0.0 : paces.reduce((a, b) => a < b ? a : b);
    final slowest = paces.isEmpty ? 0.0 : paces.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader)
          Row(
            children: [
              Text(widget.title.toUpperCase(), style: AppText.sectionTitle),
              const Spacer(),
              _UnitTab(
                label: 'KM',
                selected: !_miles,
                onTap: () => setState(() => _miles = false),
              ),
              const SizedBox(width: 6),
              _UnitTab(
                label: 'MI',
                selected: _miles,
                onTap: () => setState(() => _miles = true),
              ),
            ],
          ),
        if (widget.showHeader) const SizedBox(height: AppSpace.sm),
        if (widget.showBars)
          SplitBarChart(splits: splits, useMiles: _miles)
        else
          AppCard(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Column(
              children: [
                for (final split in splits)
                  _SplitRow(
                    split: split,
                    isFastest: !split.isPartial &&
                        split.paceSecondsPerKm == fastest &&
                        paces.length > 1,
                    isSlowest: !split.isPartial &&
                        split.paceSecondsPerKm == slowest &&
                        paces.length > 1,
                    useMiles: _miles,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _UnitTab extends StatelessWidget {
  const _UnitTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.lime : AppColors.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.pill),
        ),
        child: Text(
          label,
          style: AppText.label.copyWith(
            fontSize: 9,
            color: selected ? AppColors.onLime : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _SplitRow extends StatelessWidget {
  const _SplitRow({
    required this.split,
    required this.isFastest,
    required this.isSlowest,
    required this.useMiles,
  });

  final RunSplit split;
  final bool isFastest;
  final bool isSlowest;
  final bool useMiles;

  @override
  Widget build(BuildContext context) {
    final accent = isFastest
        ? AppColors.lime
        : isSlowest
            ? AppColors.warning
            : AppColors.textPrimary;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: 9,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '${split.index}',
              style: AppText.metric(size: 15, color: AppColors.textTertiary),
            ),
          ),
          SizedBox(
            width: 62,
            child: Text(
              Fmt.distance(split.distanceMeters, useMiles: useMiles),
              style: AppText.bodyStrong.copyWith(fontSize: 12.5),
            ),
          ),
          SizedBox(
            width: 62,
            child: Text(
              Fmt.duration(split.duration),
              style: AppText.body.copyWith(fontSize: 12.5),
            ),
          ),
          const Spacer(),
          Text(
            Fmt.pace(split.paceSecondsPerKm, useMiles: useMiles),
            style: AppText.metric(size: 17, color: accent),
          ),
          const SizedBox(width: 3),
          Text(
            '/${Fmt.unitLabelLower(useMiles: useMiles)}',
            style: AppText.label.copyWith(fontSize: 8.5),
          ),
          if (isFastest) ...[
            const SizedBox(width: 6),
            const Icon(Icons.bolt_rounded, size: 12, color: AppColors.lime),
          ],
        ],
      ),
    );
  }
}
