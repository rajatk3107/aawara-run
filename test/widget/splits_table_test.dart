import 'package:aawara_run/domain/engines/splits_engine.dart';
import 'package:aawara_run/domain/models/distances.dart';
import 'package:aawara_run/presentation/widgets/activity_charts.dart';
import 'package:aawara_run/presentation/widgets/splits_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../engines/track_test.dart' show buildTrack;
import '../support/sim_route.dart';

Widget wrap(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  final sim = SimRoute(startLat: 12.9716, startLon: 77.5946);
  const engine = SplitsEngine();

  final track = buildTrack(sim.straight(meters: 5200));
  final km = engine.compute(track, unitMeters: 1000, unitLabel: 'km');
  final mi = engine.compute(
    track,
    unitMeters: Distances.mile,
    unitLabel: 'mi',
  );

  group('SplitsTable', () {
    testWidgets('shows km splits when the preference is kilometres',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          SplitsTable(kmSplits: km, mileSplits: mi, useMiles: false, showBars: false),
        ),
      );
      await tester.pumpAndSettle();

      // 5 complete km splits + a partial.
      expect(find.text('1.00'), findsWidgets);
      expect(find.text('/km'), findsWidgets);
      expect(find.text('/mi'), findsNothing);
    });

    testWidgets('shows mile splits when the preference is miles',
        (tester) async {
      await tester.pumpWidget(
        wrap(SplitsTable(kmSplits: km, mileSplits: mi, useMiles: true, showBars: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text('/mi'), findsWidgets);
      expect(find.text('/km'), findsNothing);
    });

    testWidgets('switching to MI works even when the preference is km',
        (tester) async {
      await tester.pumpWidget(
        wrap(SplitsTable(kmSplits: km, mileSplits: mi, useMiles: false, showBars: false)),
      );
      await tester.pumpAndSettle();

      expect(find.text('/km'), findsWidgets);

      await tester.tap(find.text('MI'));
      await tester.pumpAndSettle();

      expect(find.text('/mi'), findsWidgets);
      expect(find.text('/km'), findsNothing);
    });

    testWidgets('switching back to KM works', (tester) async {
      await tester.pumpWidget(
        wrap(SplitsTable(kmSplits: km, mileSplits: mi, useMiles: true, showBars: false)),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('KM'));
      await tester.pumpAndSettle();

      expect(find.text('/km'), findsWidgets);
    });

    testWidgets('renders nothing when both sets are empty', (tester) async {
      await tester.pumpWidget(
        wrap(
          const SplitsTable(kmSplits: [], mileSplits: [], useMiles: false, showBars: false),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('KM'), findsNothing);
      expect(find.text('MI'), findsNothing);
    });

    testWidgets('bar mode renders the split bar chart', (tester) async {
      await tester.pumpWidget(
        wrap(SplitsTable(kmSplits: km, mileSplits: mi, useMiles: false)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SplitBarChart), findsOneWidget);
      // Header columns are present.
      expect(find.text('PACE'), findsOneWidget);
      expect(find.text('ELEV'), findsOneWidget);
    });

    testWidgets('bar mode still switches units', (tester) async {
      await tester.pumpWidget(
        wrap(SplitsTable(kmSplits: km, mileSplits: mi, useMiles: false)),
      );
      await tester.pumpAndSettle();

      // 'KM' appears twice in bar mode: the tab and the column header.
      expect(find.text('KM'), findsWidgets);
      await tester.tap(find.text('MI').first);
      await tester.pumpAndSettle();

      // The column header follows the unit.
      expect(find.text('MI'), findsWidgets);
    });

    testWidgets('mile tab shows fewer rows than the km tab', (tester) async {
      await tester.pumpWidget(
        wrap(SplitsTable(kmSplits: km, mileSplits: mi, useMiles: false, showBars: false)),
      );
      await tester.pumpAndSettle();

      final kmRows = tester.widgetList(find.byType(Row)).length;

      await tester.tap(find.text('MI'));
      await tester.pumpAndSettle();

      final miRows = tester.widgetList(find.byType(Row)).length;
      expect(miRows, lessThan(kmRows));
    });
  });
}
