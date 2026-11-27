import 'dart:async';

import 'package:aawara_run/presentation/widgets/rebuild_progress.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Completer<String> gate;
  late void Function(int, int) report;
  String? result;

  Future<void> pump(WidgetTester tester) async {
    gate = Completer<String>();
    result = null;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            result = await withRebuildProgress(context, (onProgress) {
              report = onProgress;
              return gate.future;
            });
          },
          child: const Text('go'),
        ),
      ),
    ));
    await tester.tap(find.text('go'));
    await tester.pump();
  }

  testWidgets('a slow rebuild shows progress, then closes', (tester) async {
    await pump(tester);
    expect(find.byType(AlertDialog), findsNothing);
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('Rebuilding records'), findsOneWidget);
    report(1, 4);
    await tester.pump();
    expect(find.text('1 of 4 activities'), findsOneWidget);
    gate.complete('ok');
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(result, 'ok');
  });

  testWidgets('a quick rebuild never shows the dialog', (tester) async {
    await pump(tester);
    gate.complete('fast');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsNothing);
    expect(result, 'fast');
  });
}
