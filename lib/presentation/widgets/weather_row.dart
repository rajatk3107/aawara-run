import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/providers.dart';
import '../../core/theme/app_theme.dart';
import 'weather_icon.dart';

/// The weather at the start, when known; nothing otherwise.
class WeatherRow extends ConsumerWidget {
  const WeatherRow({super.key, required this.activityId});

  final String activityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = ref.watch(activityWeatherProvider(activityId)).valueOrNull;
    if (w == null) return const SizedBox.shrink();
    final useMiles = ref.watch(settingsProvider).valueOrNull?.useMiles ?? false;
    return Padding(
      key: const Key('activity-weather'),
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: Row(
        children: [
          Icon(weatherIcon(w.code), size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpace.sm),
          Expanded(
            child: Text(
              w.summary(useMiles: useMiles),
              style: AppText.body.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
