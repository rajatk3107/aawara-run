import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/workout.dart';
import '../widgets/common.dart';

/// Builds an interval workout: warm-up, a repeated rep with recovery, and
/// a cool-down. Saves it and returns it.
class WorkoutBuilderScreen extends ConsumerStatefulWidget {
  const WorkoutBuilderScreen({super.key});

  @override
  ConsumerState<WorkoutBuilderScreen> createState() =>
      _WorkoutBuilderScreenState();
}

class _WorkoutBuilderScreenState extends ConsumerState<WorkoutBuilderScreen> {
  final _name = TextEditingController();
  final _amount = TextEditingController(text: '400');
  final _recover = TextEditingController(text: '90');
  int _warmup = 10;
  int _cooldown = 10;
  int _reps = 6;
  bool _byDistance = true;
  PaceKind _pace = PaceKind.interval;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _recover.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = double.tryParse(_amount.text.trim());
    final recover = int.tryParse(_recover.text.trim()) ?? 0;
    if (amount == null || amount <= 0) {
      setState(
        () => _error = _byDistance
            ? 'Enter the rep distance in metres'
            : 'Enter the rep length in minutes',
      );
      return;
    }
    final name = _name.text.trim().isEmpty
        ? '$_reps × ${_byDistance ? '${amount.round()} m' : '${amount.round()} min'}'
        : _name.text.trim();
    final workout = Workout(
      id: '',
      name: name,
      warmup: [
        if (_warmup > 0)
          WorkoutStep(
            StepKind.warmup,
            time: Duration(minutes: _warmup),
            pace: PaceKind.easy,
          ),
      ],
      reps: _reps,
      repeat: [
        _byDistance
            ? WorkoutStep(StepKind.work, meters: amount, pace: _pace)
            : WorkoutStep(
                StepKind.work,
                time: Duration(seconds: (amount * 60).round()),
                pace: _pace,
              ),
        if (recover > 0)
          WorkoutStep(StepKind.recover, time: Duration(seconds: recover)),
      ],
      cooldown: [
        if (_cooldown > 0)
          WorkoutStep(
            StepKind.cooldown,
            time: Duration(minutes: _cooldown),
            pace: PaceKind.easy,
          ),
      ],
    );
    final saved = await ref.read(workoutRepositoryProvider).add(workout);
    ref.invalidate(savedWorkoutsProvider);
    if (mounted) Navigator.of(context).pop(saved);
  }

  Widget _minutes(String label, String key, int value, ValueChanged<int> set) =>
      Padding(
        padding: const EdgeInsets.only(bottom: AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: AppText.label),
            const SizedBox(height: AppSpace.sm),
            Wrap(
              spacing: AppSpace.sm,
              children: [
                for (final m in const [0, 5, 10, 15])
                  AppChip(
                    key: Key('$key-$m'),
                    label: m == 0 ? 'None' : '$m min',
                    selected: value == m,
                    onTap: () => setState(() => set(m)),
                  ),
              ],
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: AppColors.bg,
        title: const Text('New workout'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.lg,
          AppSpace.xxl * 2,
        ),
        children: [
          TextField(
            key: const Key('builder-name'),
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: AppSpace.lg),
          _minutes('Warm-up', 'builder-warmup', _warmup, (m) => _warmup = m),
          Text('REPEATS', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Row(
            children: [
              IconButton(
                key: const Key('builder-reps-minus'),
                onPressed: _reps > 1 ? () => setState(() => _reps--) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text('$_reps', style: AppText.metric(size: 28)),
              IconButton(
                key: const Key('builder-reps-plus'),
                onPressed: _reps < 30 ? () => setState(() => _reps++) : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
              const SizedBox(width: AppSpace.sm),
              Text('times', style: AppText.caption),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            children: [
              AppChip(
                key: const Key('builder-work-distance'),
                label: 'Distance',
                selected: _byDistance,
                onTap: () => setState(() {
                  _byDistance = true;
                  _amount.text = '400';
                }),
              ),
              AppChip(
                key: const Key('builder-work-time'),
                label: 'Time',
                selected: !_byDistance,
                onTap: () => setState(() {
                  _byDistance = false;
                  _amount.text = '3';
                }),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            key: const Key('builder-work-amount'),
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: _byDistance
                  ? 'Each rep (metres)'
                  : 'Each rep (minutes)',
              errorText: _error,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text('REP PACE', style: AppText.label),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final (p, label) in const [
                (PaceKind.none, 'Any'),
                (PaceKind.easy, 'Easy'),
                (PaceKind.marathon, 'Marathon'),
                (PaceKind.threshold, 'Threshold'),
                (PaceKind.interval, 'Interval'),
                (PaceKind.repetition, 'Repetition'),
              ])
                AppChip(
                  key: Key('builder-pace-${p.name}'),
                  label: label,
                  selected: _pace == p,
                  onTap: () => setState(() => _pace = p),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          TextField(
            key: const Key('builder-recover'),
            controller: _recover,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Recovery after each rep (seconds)',
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          _minutes(
            'Cool-down',
            'builder-cooldown',
            _cooldown,
            (m) => _cooldown = m,
          ),
          const SizedBox(height: AppSpace.md),
          LimeButton(
            key: const Key('builder-save'),
            label: 'SAVE WORKOUT',
            onPressed: _save,
          ),
        ],
      ),
    );
  }
}
