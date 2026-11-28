import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Shows the weekly summary as a scheduled notification.
abstract class WeeklyNotifier {
  /// Asks to post notifications (Android 13+); false when refused.
  Future<bool> requestPermission();

  /// Replaces any pending summary with one at [at].
  Future<void> schedule(DateTime at, String title, String body);
  Future<void> cancel();
}

class LocalWeeklyNotifier implements WeeklyNotifier {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const id = 7001;
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'weekly_summary',
      'Weekly summary',
      channelDescription: 'Your totals for last week, on Monday morning',
    ),
  );

  Future<void> _init() async {
    if (_ready) return;
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> requestPermission() async {
    try {
      await _init();
      return await _android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> schedule(DateTime at, String title, String body) async {
    await _init();
    await _plugin.cancel(id);
    // The moment, expressed in UTC; no timezone database needed.
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(at, tz.UTC),
      _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id);
  }
}
