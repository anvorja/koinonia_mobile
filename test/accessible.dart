import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// The page that is open, for who listens to the screen, has a tired sight or an unsteady hand.
Future<void> expectAccessible(WidgetTester tester) async {
  final handle = tester.ensureSemantics();
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
  handle.dispose();
  expect(await lostWithLargeText(tester), isEmpty);
}

/// What overflows or is cut with the text at double size. A name that ends in dots on purpose is not counted.
Future<List<String>> lostWithLargeText(WidgetTester tester) async {
  final device = tester.platformDispatcher.textScaleFactor;
  tester.platformDispatcher.textScaleFactorTestValue = 2;
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  final overflow = tester.takeException();
  final lost = [
    if (overflow != null) '$overflow',
    for (final element in find.byType(RichText).evaluate())
      if (element.renderObject case final RenderParagraph text
          when text.overflow != TextOverflow.ellipsis || text.maxLines != 1)
        if (text.hasSize && text.didExceedMaxLines) text.text.toPlainText(),
  ];
  tester.platformDispatcher.textScaleFactorTestValue = device;
  await tester.pumpAndSettle();
  return lost;
}
