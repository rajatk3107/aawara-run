import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../domain/models/workout.dart';
import '../screens/workout_builder_screen.dart';

/// The choice from the workout sheet; [workout] null means a free run.
class WorkoutPick {
  const WorkoutPick(this.workout);
  final Workout? workout;
}

/// Free run, a template, one of your workouts, or a new one. Null when
/// dismissed.
Future<WorkoutPick?> showWorkoutPicker(
  BuildContext context,
  WidgetRef ref, {
  Workout? selected,
}) async {
  final saved = await ref.read(savedWorkoutsProvider.future);
  if (!context.mounted) return null;
  final picked = await showModalBottomSheet<Object>(
    context: context,
    backgroundColor: AppColors.surface,
    isScrollControlled: true,
    builder: (context) {
      Widget tile(
        String key,
        String title,
        String? subtitle,
        Object value, {
        IconData icon = Icons.fitness_center_rounded,
      }) => ListTile(
        key: Key(key),
        leading: Icon(
          icon,
          color:
              (value is Workout && value.id == selected?.id) ||
                  (value == 'free' && selected == null)
              ? AppColors.lime
              : AppColors.textSecondary,
        ),
        title: Text(title),
        subtitle: subtitle == null ? null : Text(subtitle),
        onTap: () => Navigator.of(context).pop(value),
      );
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (context, scroll) => ListView(
          controller: scroll,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Text('Workout', style: AppText.bodyStrong),
            ),
            tile(
              'workout-free',
              'Free run',
              'Just record',
              'free',
              icon: Icons.directions_run_rounded,
            ),
            for (final w in Workout.templates)
              tile('workout-${w.id}', w.name, w.summary, w),
            for (final w in saved)
              tile(
                'workout-${w.id}',
                w.name,
                w.summary,
                w,
                icon: Icons.bookmark_rounded,
              ),
            tile(
              'workout-new',
              'New workout…',
              'Build your own intervals',
              'new',
              icon: Icons.add_rounded,
            ),
            const SizedBox(height: AppSpace.lg),
          ],
        ),
      );
    },
  );
  if (!context.mounted || picked == null) return null;
  if (picked == 'free') return const WorkoutPick(null);
  if (picked is Workout) return WorkoutPick(picked);
  final built = await Navigator.of(context).push<Workout>(
    MaterialPageRoute(builder: (_) => const WorkoutBuilderScreen()),
  );
  return built == null ? null : WorkoutPick(built);
}
