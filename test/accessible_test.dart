import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'accessible.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget child) => tester.pumpWidget(
    MaterialApp(
      home: Scaffold(body: SizedBox(width: 300, child: child)),
    ),
  );

  testWidgets('what does not fit with large text is noticed', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await show(tester, const Row(children: [Text('Doce letras')]));
    expect(await lostWithLargeText(tester), hasLength(1));
  });

  testWidgets('what is cut with large text is noticed', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await show(
      tester,
      const Text('Una ayuda que ocupa dos renglones.', maxLines: 2),
    );
    expect(await lostWithLargeText(tester), hasLength(1));
  });

  testWidgets('what fits passes', (tester) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await show(tester, const Text('Una ayuda que ocupa dos renglones.'));
    expect(await lostWithLargeText(tester), isEmpty);
  });
}
