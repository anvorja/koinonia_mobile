import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/app/start_gate.dart';

void main() {
  const app = MaterialApp(home: Text('Inicio'));

  testWidgets('it asks again until the phone is ready', (tester) async {
    var asked = 0;
    await tester.pumpWidget(
      StartGate(
        prepare: () {
          asked++;
          return switch (asked) {
            1 => throw StateError('too early'),
            2 => Completer<Widget>().future,
            _ => Future.value(app),
          };
        },
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 250));
    await tester.pump();
    expect(asked, 3);
    expect(find.text('Inicio'), findsOneWidget);
  });

  testWidgets('it never stays blank', (tester) async {
    var ready = false;
    await tester.pumpWidget(
      StartGate(
        attempts: 2,
        prepare: () async => ready ? app : throw StateError('broken'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No pudimos abrir Koinonía'), findsOneWidget);
    ready = true;
    await tester.tap(find.text('Reintentar'));
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsOneWidget);
  });
}
