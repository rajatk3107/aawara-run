import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/models/sport.dart';

const _categoryLabels = {
  SportCategory.foot: 'Foot',
  SportCategory.cycle: 'Cycling',
  SportCategory.fitness: 'Fitness',
  SportCategory.water: 'Water',
  SportCategory.other: 'Other',
};

/// Icon for a sport, used in pickers and chips.
IconData sportIcon(SportType s) => switch (s.category) {
      SportCategory.cycle => Icons.directions_bike_rounded,
      SportCategory.water => Icons.pool_rounded,
      SportCategory.fitness => s == SportType.yoga
          ? Icons.self_improvement_rounded
          : Icons.fitness_center_rounded,
      _ => s == SportType.walk || s == SportType.hike
          ? Icons.hiking_rounded
          : s == SportType.wheelchair
              ? Icons.accessible_forward_rounded
              : Icons.directions_run_rounded,
    };

/// Bottom sheet listing sports grouped by category, with search.
/// Returns the chosen sport, or null when dismissed.
Future<SportType?> showSportPicker(
  BuildContext context, {
  SportType? selected,
  bool gpsOnly = false,
}) {
  return showModalBottomSheet<SportType>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
    ),
    builder: (_) => _SportPicker(selected: selected, gpsOnly: gpsOnly),
  );
}

class _SportPicker extends StatefulWidget {
  const _SportPicker({this.selected, required this.gpsOnly});

  final SportType? selected;
  final bool gpsOnly;

  @override
  State<_SportPicker> createState() => _SportPickerState();
}

class _SportPickerState extends State<_SportPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final sports = SportType.values.where((s) =>
        (!widget.gpsOnly || s.recordsWithGps) &&
        (q.isEmpty || s.label.toLowerCase().contains(q)));

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (context, scroll) => Column(
        children: [
          const SizedBox(height: AppSpace.md),
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.hairline,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpace.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Choose a sport', style: AppText.title),
                const SizedBox(height: AppSpace.md),
                TextField(
                  key: const Key('sport-search'),
                  onChanged: (v) => setState(() => _query = v),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded),
                    hintText: 'Search',
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: scroll,
              children: [
                for (final cat in SportCategory.values)
                  if (sports.any((s) => s.category == cat)) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                          AppSpace.lg, AppSpace.md, AppSpace.lg, AppSpace.xs),
                      child: Text(_categoryLabels[cat]!.toUpperCase(),
                          style: AppText.label),
                    ),
                    for (final s in sports.where((s) => s.category == cat))
                      ListTile(
                        leading: Icon(sportIcon(s),
                            color: s == widget.selected
                                ? AppColors.lime
                                : AppColors.textSecondary),
                        title: Text(s.label),
                        trailing: s == widget.selected
                            ? const Icon(Icons.check_rounded,
                                color: AppColors.lime)
                            : null,
                        onTap: () => Navigator.of(context).pop(s),
                      ),
                  ],
                if (sports.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(AppSpace.xl),
                    child: Text('No sport matches "$_query".',
                        style: AppText.caption),
                  ),
                const SizedBox(height: AppSpace.xl),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
