import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:koinonia_mobile/core/theme/app_theme.dart';

void main() {
  testWidgets('buttons look small and keep room for the finger', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Center(
          child: Column(
            children: [
              FilledButton(onPressed: () {}, child: const Text('Uno')),
              OutlinedButton(onPressed: () {}, child: const Text('Dos')),
            ],
          ),
        ),
      ),
    );
    for (final type in [FilledButton, OutlinedButton]) {
      final button = find.byType(type);
      final seen = find.descendant(of: button, matching: find.byType(Material));
      expect(tester.getSize(button).height, 48);
      expect(tester.getSize(seen).height, 40);
    }
  });
}
