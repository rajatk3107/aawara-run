import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/engines/progress_engine.dart';

/// A month grid with active days marked, for browsing the streak.
Future<void> showStreakCalendar(
  BuildContext context, {
  required List<ActivityFacts> facts,
  required DateTime now,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.surface,
    builder: (_) => _StreakCalendar(facts: facts, now: now),
  );
}

class _StreakCalendar extends StatefulWidget {
  const _StreakCalendar({required this.facts, required this.now});

  final List<ActivityFacts> facts;
  final DateTime now;

  @override
  State<_StreakCalendar> createState() => _StreakCalendarState();
}

class _StreakCalendarState extends State<_StreakCalendar> {
  late DateTime _month = DateTime(widget.now.year, widget.now.month);

  bool get _isCurrentMonth =>
      _month.year == widget.now.year && _month.month == widget.now.month;

  void _shift(int months) =>
      setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final streak = ProgressEngine.streakWeeks(widget.facts, now: widget.now);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final active = ProgressEngine.byDay(widget.facts, _month,
        DateTime(_month.year, _month.month, daysInMonth));
    final leading = _month.weekday - DateTime.monday;
    final cells = <int?>[
      for (var i = 0; i < leading; i++) null,
      for (var d = 1; d <= daysInMonth; d++) d,
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    final today = DateTime(widget.now.year, widget.now.month, widget.now.day);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$streak week streak', style: AppText.title),
            const SizedBox(height: 4),
            Text('Weeks in a row with at least one activity.',
                style: AppText.caption),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                IconButton(
                  key: const Key('cal-prev'),
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                Expanded(
                  child: Center(
                    child: Text(DateFormat('MMMM y').format(_month),
                        style: AppText.bodyStrong),
                  ),
                ),
                IconButton(
                  key: const Key('cal-next'),
                  onPressed: _isCurrentMonth ? null : () => _shift(1),
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
            Row(
              children: [
                for (final d in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: Center(child: Text(d, style: AppText.label)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpace.sm),
            for (var row = 0; row < cells.length ~/ 7; row++)
              Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: _Day(
                            day: cells[row * 7 + col],
                            active: cells[row * 7 + col] != null &&
                                active.containsKey(DateTime(_month.year,
                                    _month.month, cells[row * 7 + col]!)),
                            today: cells[row * 7 + col] != null &&
                                DateTime(_month.year, _month.month,
                                        cells[row * 7 + col]!) ==
                                    today,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.day, required this.active, required this.today});

  final int? day;
  final bool active;
  final bool today;

  @override
  Widget build(BuildContext context) {
    if (day == null) return const SizedBox.shrink();
    return Container(
      key: active ? const Key('cal-active') : null,
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? AppColors.lime : null,
        border: today && !active ? Border.all(color: AppColors.lime) : null,
      ),
      child: Text(
        '$day',
        style: AppText.caption.copyWith(
          color: active ? AppColors.onLime : AppColors.textSecondary,
          fontWeight: active ? FontWeight.w700 : null,
        ),
      ),
    );
  }
}
