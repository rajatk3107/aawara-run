import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/domain/models/matched_activity.dart';
import 'package:aawara_run/presentation/widgets/same_route_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

MatchedActivity _m(String id, int day, double pace) => MatchedActivity(
      activityId: id,
      name: 'Run $id',
      startedAt: DateTime(2026, 11, day, 7),
      distanceMeters: 5000,
      moving: Duration(seconds: (pace * 5).round()),
      paceSecondsPerKm: pace,
    );

void main() {
  Future<void> pump(WidgetTester tester, List<MatchedActivity> matches) async {
    await tester.pumpWidget(ProviderScope(
      overrides: [
        matchedActivitiesProvider('b').overrideWith((ref) async => matches),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: const Scaffold(
          body: SingleChildScrollView(child: SameRouteSection(activityId: 'b')),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the count, fastest and this run', (tester) async {
    await pump(tester, [_m('a', 1, 330), _m('b', 8, 300), _m('c', 15, 320)]);
    expect(find.text('Same route · 3 runs'), findsOneWidget);
    expect(find.text('FASTEST'), findsOneWidget);
    expect(find.text('Run a'), findsOneWidget);
    expect(find.text('Run c'), findsOneWidget);
    expect(find.byKey(const Key('same-route-this')), findsOneWidget);
  });

  testWidgets('is hidden when the run has no repeats', (tester) async {
    await pump(tester, [_m('b', 8, 300)]);
    expect(find.textContaining('Same route'), findsNothing);
  });
}
