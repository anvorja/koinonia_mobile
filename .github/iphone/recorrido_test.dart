import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:koinonia_mobile/main.dart' as app;

/// What a visitor sees, against the real server and without signing in. It
/// stays a while on each page, so that whoever runs it can take photos.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a visitor walks through the app', (tester) async {
    Future<void> look([int seconds = 7]) async {
      for (var tenth = 0; tenth < seconds * 10; tenth++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
    }

    await app.main();
    await look(12);
    for (final (icon, name) in [
      (Icons.explore_outlined, 'Primeros Pasos'),
      (Icons.calendar_month_outlined, 'Agenda'),
      (Icons.person_outline, 'Perfil'),
      (Icons.home_outlined, 'Inicio'),
    ]) {
      final tab = find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(icon),
      );
      expect(tab, findsOneWidget, reason: name);
      await tester.tap(tab);
      await look();
      // Down the page, as a finger does.
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await look(4);
    }
  });
}
