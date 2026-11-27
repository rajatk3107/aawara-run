import 'dart:io';

import 'package:aawara_run/application/providers.dart';
import 'package:aawara_run/core/theme/app_theme.dart';
import 'package:aawara_run/data/database/app_database.dart';
import 'package:aawara_run/data/share/share_service.dart';
import 'package:aawara_run/domain/engines/progress_engine.dart';
import 'package:aawara_run/domain/models/sport.dart';
import 'package:aawara_run/presentation/screens/monthly_recap_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeShare extends ShareService {
  _FakeShare(Directory dir)
      : super(
            tempDir: () async => dir,
            sheet: (path, {text, mime = 'image/png'}) async {});

  final calls = <(String, String)>[];

  @override
  Future<ShareOutcome> shareSheet(String path,
      {String? text, String mime = 'image/png'}) async {
    calls.add(('sheet', path));
    return ShareOutcome.sheet;
  }
}

ActivityFacts f(DateTime at, double km, {SportType sport = SportType.run}) =>
    ActivityFacts(
      startedAt: at,
      distanceMeters: km * 1000,
      moving: Duration(minutes: (km * 6).round()),
      elevationGain: 10,
      sport: sport,
    );

void main() {
  final now = DateTime(2026, 11, 27, 18);
  late AppDatabase db;
  late Directory tmp;
  late _FakeShare share;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tmp = Directory.systemTemp.createTempSync('recap');
    share = _FakeShare(tmp);
  });
  tearDown(() async {
    await db.close();
    tmp.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump();
    }
  }

  Future<void> pump(WidgetTester tester, List<ActivityFacts> facts,
      {SportType? sport}) async {
    tester.view.physicalSize = const Size(1080, 2316);
    tester.view.devicePixelRatio = 2.8;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        factsProvider.overrideWith((ref) async => facts),
        clockProvider.overrideWithValue(() => now),
        shareServiceProvider.overrideWithValue(share),
      ],
      child: MaterialApp(
        theme: AppTheme.dark(),
        home: MonthlyRecapScreen(sport: sport),
      ),
    ));
    await settle(tester);
  }

  final facts = [
    f(DateTime(2026, 11, 3, 7), 5),
    f(DateTime(2026, 11, 15, 7), 12),
    f(DateTime(2026, 10, 20, 7), 7),
  ];

  testWidgets('shows this month\'s total and the comparison', (tester) async {
    await pump(tester, facts);
    expect(find.text('NOVEMBER 2026'), findsOneWidget);
    expect(find.text('17.00'), findsOneWidget);
    expect(find.text('▲ 10.0 km vs October'), findsOneWidget);
  });

  testWidgets('the compare toggle hides the comparison', (tester) async {
    await pump(tester, facts);
    await tester.tap(find.byKey(const Key('recap-compare')));
    await tester.pump();
    expect(find.byKey(const Key('recap-vs')), findsNothing);
  });

  testWidgets('the previous month can be shown, and an empty month is zeros',
      (tester) async {
    await pump(tester, facts);
    await tester.tap(find.byKey(const Key('recap-prev')));
    await tester.pump();
    expect(find.text('OCTOBER 2026'), findsOneWidget);
    expect(find.text('7.00'), findsOneWidget);
    await tester.tap(find.byKey(const Key('recap-prev')));
    await tester.pump();
    expect(find.text('SEPTEMBER 2026'), findsOneWidget);
    expect(find.text('0.00'), findsOneWidget);
  });

  testWidgets('More shares the recap image', (tester) async {
    await pump(tester, facts);
    final more = find.byKey(const Key('target-more'));
    await tester.ensureVisible(more);
    await tester.tap(more);
    for (var i = 0; i < 150 && share.calls.isEmpty; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
    expect(share.calls.single.$1, 'sheet');
    expect(share.calls.single.$2, endsWith('.png'));
  });

  testWidgets('a recap for one sport counts only that sport', (tester) async {
    await pump(tester, [
      ...facts,
      f(DateTime(2026, 11, 10, 7), 40, sport: SportType.ride),
    ], sport: SportType.ride);
    expect(find.text('40.00'), findsOneWidget);
    expect(find.text('RIDE RECAP'), findsOneWidget);
  });
}
