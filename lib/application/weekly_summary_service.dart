import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/engines/progress_engine.dart';
import '../domain/engines/weekly_summary.dart';
import '../domain/models/sport.dart';
import 'providers.dart';

typedef Reader = T Function<T>(ProviderListenable<T> provider);

/// Schedules next Monday's summary from the activities as they are now.
/// Does nothing while the setting is off; never throws.
Future<void> rescheduleWeeklySummary(Reader read) async {
  try {
    final settings = await read(settingsProvider.future);
    if (!settings.weeklySummary) return;
    final rows = await read(activityRepositoryProvider).allActivities();
    final facts = [
      for (final r in rows)
        ActivityFacts(
          id: r.id,
          startedAt: r.startedAt,
          distanceMeters: r.distanceMeters,
          moving: Duration(milliseconds: r.movingMs),
          elevationGain: r.elevationGain,
          sport: SportType.fromId(r.sportType),
        ),
    ];
    final m = WeeklySummary.compute(
      facts,
      now: read(clockProvider)(),
      useMiles: settings.useMiles,
    );
    final notifier = read(weeklyNotifierProvider);
    if (m == null) {
      await notifier.cancel();
    } else {
      await notifier.schedule(m.fireAt, m.title, m.body);
    }
  } catch (_) {
    // Best effort: the next change or start tries again.
  }
}
